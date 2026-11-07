"use client";

/**
 * Red cercana de SOS (sin servidor). El SOS viaja como texto compacto "AYNI1.<base64url>" (ver sos-codec.ts).
 * Transporte: **Google Nearby Connections** (Bluetooth / Wi-Fi Direct / hotspot) mediante el plugin Capacitor
 * "AyniNearby" (android/app/src/main/java/pe/ayni/vecinal/AyniNearbyPlugin.java), solo dentro de la app Android.
 * En el navegador no hay Nearby (la PWA no puede); ahí solo funciona BroadcastChannel entre pestañas, para pruebas.
 * Reglas de malla: dedupe por id, TTL de 6 saltos, solo se guardan SOS recientes y con trama válida.
 * Los SOS recibidos por la red NO están verificados por el servidor: se muestran marcados como tales.
 */
import { Capacitor, registerPlugin, type PluginListenerHandle } from "@capacitor/core";
import { db, type Publicacion, type SOSRed } from "./db";
import { decidirRetransmision, desempaquetarSOS, empaquetarSOS, fechaCreible, TTL_INICIAL, type SOSCompacto } from "./sos-codec";
import { distanciaM, type Ubicacion } from "./geo";

/** Plugin nativo (android/.../AyniNearbyPlugin.java): Google Nearby Connections. Solo existe dentro de la app Android. */
interface AyniNearbyPlugin {
  iniciar(): Promise<EstadoPlugin>;
  detener(): Promise<EstadoPlugin>;
  enviar(o: { payload: string }): Promise<{ enviados: number }>;
  estado(): Promise<EstadoPlugin>;
  addListener(ev: "sos", fn: (d: { payload: string; de: string }) => void): Promise<PluginListenerHandle>;
  addListener(ev: "estado", fn: (d: EstadoPlugin) => void): Promise<PluginListenerHandle>;
}
interface EstadoPlugin {
  activo: boolean;
  conectados: number;
  descubiertos: number;
}

export interface EstadoNearby extends EstadoPlugin {
  /** true solo dentro de la app Android (Capacitor); en el navegador no hay Nearby */
  nativo: boolean;
  error: string | null;
}

const CANAL = "ayni-sos";
const VIGENCIA_MS = 48 * 3600 * 1000;
const REENVIO_MAX = 30;

let bc: BroadcastChannel | null = null;
let plugin: AyniNearbyPlugin | null = null;
let manejadores: PluginListenerHandle[] = [];
let estado: EstadoNearby = { nativo: false, activo: false, conectados: 0, descubiertos: 0, error: null };
const oyentes = new Set<() => void>();

export const alCambiar = (fn: () => void) => {
  oyentes.add(fn);
  return () => void oyentes.delete(fn);
};
const avisar = () => oyentes.forEach((f) => f());

export const esNativo = () => typeof window !== "undefined" && Capacitor.isNativePlatform();
export const estadoNearby = (): EstadoNearby => estado;
function fijarEstado(e: Partial<EstadoNearby>) {
  estado = { ...estado, ...e };
  avisar();
}

/** Envía el texto a los celulares conectados por Nearby (y a otras pestañas, para pruebas). */
async function difundir(b64: string) {
  bc?.postMessage(b64);
  if (plugin && estado.activo) {
    try {
      await plugin.enviar({ payload: b64 });
    } catch (e) {
      console.warn("Nearby no pudo enviar", e);
    }
  }
}

/** Al conectarse un celular nuevo se le entregan los SOS recientes que aún pueden saltar (store-and-forward). */
async function reenviarRecientes() {
  const desde = Date.now() - VIGENCIA_MS;
  const filas = (await db.sos_red.where("recibido_en").above(desde).toArray()).sort((a, b) => b.recibido_en - a.recibido_en).slice(0, REENVIO_MAX);
  for (const f of filas) {
    const ttl = f.propio ? TTL_INICIAL : f.datos.ttl - 1;
    if (ttl < 0) continue;
    await difundir(empaquetarSOS({ ...f.datos, ttl }));
  }
}

/** Recibe un texto (de cualquier transporte): valida, deduplica, guarda y retransmite. */
export async function recibirSOS(texto: string, via: SOSRed["via"]): Promise<"nuevo" | "repetido" | "invalido"> {
  const s = desempaquetarSOS(texto);
  if (!s || !fechaCreible(s)) return "invalido";
  const ya = await db.sos_red.get(s.id);
  const d = decidirRetransmision(!!ya, s);
  if (!d.guardar) return "repetido";
  await db.sos_red.put({ id: s.id, datos: s, recibido_en: Date.now(), via, propio: false });
  if (d.retransmitir) await difundir(empaquetarSOS(d.retransmitir));
  avisar();
  return "nuevo";
}

/** Arranca los oyentes. Devuelve la función para detenerlos. */
export function iniciarRedCercana(): () => void {
  if (typeof window === "undefined") return () => {};
  if ("BroadcastChannel" in window) {
    bc = new BroadcastChannel(CANAL);
    bc.onmessage = (ev) => {
      if (typeof ev.data === "string") recibirSOS(ev.data, "bc");
    };
  }
  if (esNativo()) {
    plugin = registerPlugin<AyniNearbyPlugin>("AyniNearby");
    estado = { ...estado, nativo: true };
    let previos = 0;
    Promise.all([
      plugin.addListener("sos", (d) => void recibirSOS(d.payload, "nearby")),
      plugin.addListener("estado", (d) => {
        const subio = d.conectados > previos;
        previos = d.conectados;
        fijarEstado(d);
        if (subio) void reenviarRecientes();
      }),
    ]).then((hs) => (manejadores = hs));
  }
  limpiarViejos();
  return () => {
    bc?.close();
    bc = null;
    manejadores.forEach((h) => h.remove());
    manejadores = [];
    plugin = null;
  };
}

/** Enciende Nearby (pide permisos de Bluetooth/Wi-Fi cercano la primera vez). No hace nada fuera de la app Android. */
export async function encenderNearby(): Promise<boolean> {
  if (!plugin || estado.activo) return estado.activo;
  try {
    fijarEstado({ ...(await plugin.iniciar()), error: null });
    return true;
  } catch (e) {
    fijarEstado({ activo: false, error: (e as Error)?.message ?? "No se pudo activar la red cercana" });
    return false;
  }
}

export async function apagarNearby(): Promise<void> {
  if (!plugin || !estado.activo) return;
  try {
    fijarEstado({ ...(await plugin.detener()), error: null });
  } catch {
    /* ya estaba detenido */
  }
}

async function limpiarViejos() {
  const limite = Date.now() - VIGENCIA_MS;
  await db.sos_red.where("recibido_en").below(limite).delete();
}

/** Publica mi SOS también en la red cercana (se llama al crear un reporte/recurso de emergencia). */
export async function difundirMiSOS(p: Pick<Publicacion, "client_id" | "tipo" | "categoria" | "titulo" | "descripcion" | "contacto" | "lat" | "lng" | "urgencia">) {
  if (p.tipo !== "emergencia_reporte" && p.tipo !== "emergencia_recurso") return;
  const s: SOSCompacto = {
    id: p.client_id,
    tipo: p.tipo,
    categoria: p.categoria,
    urgencia: (p.urgencia ?? 2) as 1 | 2 | 3,
    lat: p.lat,
    lng: p.lng,
    creado_en: Math.floor(Date.now() / 1000),
    titulo: p.titulo,
    descripcion: p.descripcion,
    contacto: p.contacto,
    ttl: TTL_INICIAL,
  };
  await db.sos_red.put({ id: s.id, datos: s, recibido_en: Date.now(), via: "propio", propio: true });
  await difundir(empaquetarSOS(s));
  avisar();
}

export const sosRecibidos = () => db.sos_red.orderBy("recibido_en").reverse().toArray();

/** SOS de la red como publicaciones listables (ordenables y filtrables como las demás). */
export async function sosRedComoPublicaciones(ubicacion: Ubicacion, radio_m: number, tipos: string[] | null, excluir: Set<string>): Promise<Publicacion[]> {
  const rows = await db.sos_red.toArray();
  return rows
    .filter((r) => !excluir.has(r.id) && (!tipos || tipos.includes(r.datos.tipo)))
    .map((r) => {
      const s = r.datos;
      const d = distanciaM(ubicacion, { lat: s.lat, lng: s.lng });
      return {
        id: s.id,
        client_id: s.id,
        autor_id: "",
        autor_nombre: r.propio ? "Yo" : "Red cercana",
        autor_avatar: null,
        autor_verificado: false,
        tipo: s.tipo,
        categoria: s.categoria,
        titulo: s.titulo,
        descripcion: s.descripcion,
        precio_ref: null,
        contacto: s.contacto,
        lat: s.lat,
        lng: s.lng,
        radio_m: 3000,
        estado: "activa" as const,
        urgencia: s.urgencia,
        emergencia_id: null,
        imagen_url: null,
        creado_en: new Date(s.creado_en * 1000).toISOString(),
        distancia_m: d,
        avales: 0,
        avalado_por_mi: false,
        es_mia: r.propio,
        via_red: true,
      } satisfies Publicacion;
    })
    .filter((p) => (p.distancia_m ?? 0) <= Math.max(radio_m, 3000));
}
