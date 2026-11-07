// Capa de datos: Supabase cuando hay red, Dexie (IndexedDB) como caché y cola offline.
import { supabase, esErrorDeRed } from "./supabase";
import { db, kvGet, kvSet, type Publicacion, type PublicarPayload, type RecursoEmergencia } from "./db";
import { distanciaM, type Ubicacion } from "./geo";
import type { Tipo } from "./tipos";

export interface FiltroCercanas {
  /** "recientes": lo último primero (tablero SOS). Por defecto: relevancia (urgencia, avales, cercanía). */
  orden?: "relevancia" | "recientes";
  ubicacion: Ubicacion;
  radio_m: number;
  tipos?: Tipo[] | null;
  soloActivas?: boolean;
  limite?: number;
}

export interface ResultadoLista {
  items: Publicacion[];
  desdeCache: boolean;
}

function ordenar(items: Publicacion[], orden: "relevancia" | "recientes" = "relevancia"): Publicacion[] {
  if (orden === "recientes") return [...items].sort((a, b) => b.creado_en.localeCompare(a.creado_en));
  return [...items].sort((a, b) => {
    const ua = a.tipo.startsWith("emergencia_") ? a.urgencia ?? 1 : 0;
    const ub = b.tipo.startsWith("emergencia_") ? b.urgencia ?? 1 : 0;
    if (ua !== ub) return ub - ua;
    if ((a.pendiente ? 1 : 0) !== (b.pendiente ? 1 : 0)) return a.pendiente ? -1 : 1;
    if (a.avales !== b.avales) return b.avales - a.avales;
    return (a.distancia_m ?? 0) - (b.distancia_m ?? 0);
  });
}

async function pendientesLocales(f: FiltroCercanas): Promise<Publicacion[]> {
  const rows = await db.publicaciones.filter((p) => !!p.pendiente).toArray();
  return filtrarLocal(rows, f);
}

function filtrarLocal(rows: Publicacion[], f: FiltroCercanas): Publicacion[] {
  return rows
    .filter((p) => !f.tipos || f.tipos.includes(p.tipo))
    .filter((p) => f.soloActivas === false || p.estado === "activa" || p.estado === "en_atencion")
    .map((p) => ({ ...p, distancia_m: distanciaM(f.ubicacion, { lat: p.lat, lng: p.lng }) }))
    .filter((p) => (p.distancia_m ?? 0) <= f.radio_m);
}

/** SOS llegados por la red cercana que aún no están en la lista (dedupe por client_id). Solo para tipos de emergencia. */
async function desdeRed(f: FiltroCercanas, ya: Publicacion[]): Promise<Publicacion[]> {
  const tipos = (f.tipos ?? []).filter((t) => t === "emergencia_reporte" || t === "emergencia_recurso");
  if (tipos.length === 0) return [];
  const { sosRedComoPublicaciones } = await import("./red-cercana");
  return sosRedComoPublicaciones(f.ubicacion, f.radio_m, tipos, new Set(ya.map((p) => p.client_id)));
}

/** Lista publicaciones cercanas; si no hay red, responde desde la caché local. */
export async function listarCercanas(f: FiltroCercanas): Promise<ResultadoLista> {
  const pendientes = await pendientesLocales(f);
  try {
    const { data, error } = await supabase().rpc("publicaciones_cercanas", {
      p_lat: f.ubicacion.lat,
      p_lng: f.ubicacion.lng,
      p_radio_m: f.radio_m,
      p_tipos: f.tipos ?? null,
      p_solo_activas: f.soloActivas ?? true,
      p_limite: f.limite ?? 100,
      p_orden: f.orden ?? "relevancia",
    });
    if (error) throw error;
    const items = (data ?? []) as Publicacion[];
    // refresca caché (sin pisar las pendientes)
    await db.publicaciones.bulkPut(items.map((p) => ({ ...p, pendiente: false })));
    await kvSet("ultima_lista", { en: Date.now(), filtro: { radio_m: f.radio_m, tipos: f.tipos ?? null } });
    return { items: ordenar([...pendientes, ...items, ...(await desdeRed(f, [...pendientes, ...items]))], f.orden), desdeCache: false };
  } catch (e) {
    if (!esErrorDeRed(e)) throw e;
    const rows = await db.publicaciones.filter((p) => !p.pendiente).toArray();
    const locales = [...pendientes, ...filtrarLocal(rows, f)];
    return { items: ordenar([...locales, ...(await desdeRed(f, locales))], f.orden), desdeCache: true };
  }
}

/** Detalle de una publicación (servidor, con fallback a caché). */
export async function obtenerPublicacion(id: string, ubicacion: Ubicacion): Promise<{ item: Publicacion | null; desdeCache: boolean }> {
  const local = await db.publicaciones.get(id);
  if (local?.pendiente) return { item: local, desdeCache: true };
  try {
    const { data, error } = await supabase().rpc("publicaciones_cercanas", {
      p_lat: ubicacion.lat,
      p_lng: ubicacion.lng,
      p_radio_m: 1,
      p_solo_activas: false,
      p_id: id,
    });
    if (error) throw error;
    const item = ((data ?? []) as Publicacion[])[0] ?? null;
    if (item) await db.publicaciones.put({ ...item, pendiente: false });
    return { item, desdeCache: false };
  } catch (e) {
    if (!esErrorDeRed(e)) throw e;
    return { item: local ? { ...local, distancia_m: distanciaM(ubicacion, local) } : null, desdeCache: true };
  }
}

export interface NuevaPublicacion {
  tipo: Tipo;
  titulo: string;
  categoria?: string;
  descripcion?: string | null;
  precio_ref?: string | null;
  contacto?: string | null;
  urgencia?: 1 | 2 | 3 | null;
  emergencia_id?: string | null;
  ubicacion: Ubicacion;
  radio_m?: number;
}

/**
 * Publica. Si no hay red (o falla la red) la deja en la cola y devuelve una
 * versión optimista marcada `pendiente`. Idempotente por client_id.
 */
export async function publicar(n: NuevaPublicacion, autor: { id: string; nombre: string; verificado: boolean }): Promise<Publicacion> {
  const client_id = crypto.randomUUID();
  const payload: PublicarPayload = {
    p_client_id: client_id,
    p_tipo: n.tipo,
    p_titulo: n.titulo.trim(),
    p_lat: n.ubicacion.lat,
    p_lng: n.ubicacion.lng,
    p_categoria: n.categoria ?? "otro",
    p_descripcion: n.descripcion?.trim() || null,
    p_precio_ref: n.precio_ref?.trim() || null,
    p_contacto: n.contacto?.trim() || null,
    p_radio_m: n.radio_m ?? 1000,
    p_urgencia: n.urgencia ?? null,
    p_emergencia_id: n.emergencia_id ?? null,
  };

  const optimista: Publicacion = {
    id: client_id,
    client_id,
    autor_id: autor.id,
    autor_nombre: autor.nombre,
    autor_avatar: null,
    autor_verificado: autor.verificado,
    tipo: n.tipo,
    categoria: payload.p_categoria ?? "otro",
    titulo: payload.p_titulo,
    descripcion: payload.p_descripcion ?? null,
    precio_ref: payload.p_precio_ref ?? null,
    contacto: payload.p_contacto ?? null,
    lat: n.ubicacion.lat,
    lng: n.ubicacion.lng,
    radio_m: payload.p_radio_m ?? 1000,
    estado: "activa",
    urgencia: payload.p_urgencia ?? null,
    emergencia_id: payload.p_emergencia_id ?? null,
    imagen_url: null,
    creado_en: new Date().toISOString(),
    distancia_m: 0,
    avales: 0,
    avalado_por_mi: false,
    es_mia: true,
    pendiente: true,
  };

  if (typeof window !== "undefined" && (n.tipo === "emergencia_reporte" || n.tipo === "emergencia_recurso")) {
    // además del servidor, el SOS sale por la red cercana (Nearby / compartir) en formato compacto
    import("./red-cercana").then((m) => m.difundirMiSOS(optimista)).catch(() => {});
  }

  if (typeof navigator !== "undefined" && navigator.onLine) {
    try {
      const fila = await enviarPublicacion(payload);
      return fila;
    } catch (e) {
      if (!esErrorDeRed(e)) throw e; // error de validación/permisos: no encolar
    }
  }
  await db.transaction("rw", db.outbox, db.publicaciones, async () => {
    await db.outbox.add({ client_id, payload, creado_en: optimista.creado_en, intentos: 0 });
    await db.publicaciones.put(optimista);
  });
  return optimista;
}

async function enviarPublicacion(payload: PublicarPayload): Promise<Publicacion> {
  const { data, error } = await supabase().rpc("publicar", payload);
  if (error) throw error;
  const fila = data as { id: string; client_id: string; creado_en: string };
  // la RPC devuelve la fila cruda; releemos con la forma de lista
  const { data: det } = await supabase().rpc("publicaciones_cercanas", {
    p_lat: payload.p_lat,
    p_lng: payload.p_lng,
    p_radio_m: 1,
    p_solo_activas: false,
    p_id: fila.id,
  });
  const item = ((det ?? []) as Publicacion[])[0];
  if (item) await db.publicaciones.put({ ...item, pendiente: false });
  return item;
}

let sincronizando = false;

/** Envía la cola offline. Devuelve cuántas se enviaron y cuántas quedan. */
export async function sincronizar(): Promise<{ enviadas: number; pendientes: number }> {
  if (sincronizando) return { enviadas: 0, pendientes: await db.outbox.count() };
  if (typeof navigator !== "undefined" && !navigator.onLine) return { enviadas: 0, pendientes: await db.outbox.count() };
  sincronizando = true;
  let enviadas = 0;
  try {
    const { data: s } = await supabase().auth.getSession();
    if (!s.session) return { enviadas: 0, pendientes: await db.outbox.count() };

    const cola = await db.outbox.orderBy("seq").toArray();
    for (const item of cola) {
      try {
        const fila = await enviarPublicacion(item.payload);
        await db.transaction("rw", db.outbox, db.publicaciones, async () => {
          await db.outbox.delete(item.seq!);
          await db.publicaciones.delete(item.client_id); // fila optimista
          if (fila) await db.publicaciones.put({ ...fila, pendiente: false });
        });
        enviadas++;
      } catch (e) {
        if (esErrorDeRed(e)) break; // se volvió a ir la red: parar y reintentar luego
        // error permanente (validación): descartar para no bloquear la cola
        await db.transaction("rw", db.outbox, db.publicaciones, async () => {
          await db.outbox.delete(item.seq!);
          await db.publicaciones.delete(item.client_id);
        });
        console.warn("Publicación descartada por error permanente", e);
      }
    }

    const acciones = await db.acciones.orderBy("seq").toArray();
    for (const a of acciones) {
      try {
        if (a.tipo === "aval") {
          const { error } = await supabase().rpc("avalar", a.datos);
          if (error) throw error;
        } else if (a.tipo === "estado") {
          const { client_id, estado } = a.datos as { client_id: string; estado: string };
          const { error } = await supabase().from("publicaciones").update({ estado }).eq("client_id", client_id);
          if (error) throw error;
        } else {
          const { error } = await supabase().from("respuestas").insert(a.datos);
          if (error) throw error;
        }
        await db.acciones.delete(a.seq!);
        enviadas++;
      } catch (e) {
        if (esErrorDeRed(e)) break;
        await db.acciones.delete(a.seq!);
        console.warn("Acción descartada por error permanente", e);
      }
    }
  } finally {
    sincronizando = false;
  }
  return { enviadas, pendientes: (await db.outbox.count()) + (await db.acciones.count()) };
}

export async function contarPendientes(): Promise<number> {
  return (await db.outbox.count()) + (await db.acciones.count());
}

/** Visto Bueno Vecinal (geo-verificado en el servidor). Si no hay red, se encola. */
export async function avalar(publicacion_id: string, ubicacion: Ubicacion, comentario?: string): Promise<{ avales?: number; encolado: boolean }> {
  const datos = { p_publicacion_id: publicacion_id, p_lat: ubicacion.lat, p_lng: ubicacion.lng, p_comentario: comentario ?? null };
  try {
    const { data, error } = await supabase().rpc("avalar", datos);
    if (error) throw error;
    const r = data as { avales: number };
    const local = await db.publicaciones.get(publicacion_id);
    if (local) await db.publicaciones.put({ ...local, avales: r.avales, avalado_por_mi: true });
    return { avales: r.avales, encolado: false };
  } catch (e) {
    if (!esErrorDeRed(e)) throw e;
    await db.acciones.add({ tipo: "aval", publicacion_id, datos, creado_en: new Date().toISOString(), intentos: 0 });
    return { encolado: true };
  }
}

export type TipoRespuesta = "comentario" | "ofrezco_ayuda" | "voy_en_camino";

export async function responder(publicacion_id: string, usuario_id: string, tipo: TipoRespuesta, texto?: string): Promise<{ encolado: boolean }> {
  const datos = { publicacion_id, usuario_id, tipo, texto: texto?.trim() || null };
  try {
    const { error } = await supabase().from("respuestas").insert(datos);
    if (error) throw error;
    return { encolado: false };
  } catch (e) {
    if (!esErrorDeRed(e)) throw e;
    await db.acciones.add({ tipo: "respuesta", publicacion_id, datos, creado_en: new Date().toISOString(), intentos: 0 });
    return { encolado: true };
  }
}

export async function cambiarEstado(id: string, estado: "activa" | "resuelta" | "cerrada"): Promise<void> {
  const { error } = await supabase().from("publicaciones").update({ estado }).eq("id", id);
  if (error) throw error;
  const local = await db.publicaciones.get(id);
  if (local) await db.publicaciones.put({ ...local, estado });
}

export interface AvalDetalle {
  id: string;
  comentario: string | null;
  creado_en: string;
  perfiles: { nombre: string; avatar_url: string | null } | null;
}
export interface RespuestaDetalle {
  id: string;
  tipo: TipoRespuesta;
  texto: string | null;
  creado_en: string;
  usuario_id: string;
  perfiles: { nombre: string } | null;
}

export async function detalleExtra(publicacion_id: string): Promise<{ avales: AvalDetalle[]; respuestas: RespuestaDetalle[] }> {
  const sb = supabase();
  const [a, r] = await Promise.all([
    sb.from("avales").select("id, comentario, creado_en, perfiles(nombre, avatar_url)").eq("publicacion_id", publicacion_id).order("creado_en", { ascending: false }),
    sb.from("respuestas").select("id, tipo, texto, creado_en, usuario_id, perfiles(nombre)").eq("publicacion_id", publicacion_id).order("creado_en", { ascending: true }),
  ]);
  return {
    avales: (a.data ?? []) as unknown as AvalDetalle[],
    respuestas: (r.data ?? []) as unknown as RespuestaDetalle[],
  };
}

// ---------------------------------------------------------------- emergencia

export interface Emergencia {
  id: string;
  titulo: string;
  tipo: string;
  descripcion: string | null;
  lat: number;
  lng: number;
  radio_m: number;
  creado_en: string;
  distancia_m: number;
}

/** ¿Hay una emergencia activa que cubre esta ubicación? (con caché para offline) */
export async function emergenciaActivaEn(ubicacion: Ubicacion): Promise<{ emergencia: Emergencia | null; desdeCache: boolean }> {
  try {
    const { data, error } = await supabase().rpc("emergencia_activa_en", { p_lat: ubicacion.lat, p_lng: ubicacion.lng });
    if (error) throw error;
    const e = ((data ?? []) as Emergencia[])[0] ?? null;
    await kvSet("emergencia_activa", e);
    return { emergencia: e, desdeCache: false };
  } catch (err) {
    if (!esErrorDeRed(err)) throw err;
    const e = (await kvGet<Emergencia | null>("emergencia_activa")) ?? null;
    return { emergencia: e, desdeCache: true };
  }
}

/** Directorio de emergencia: se precarga en IndexedDB para que exista sin red. */
export async function recursosEmergencia(ubicacion: Ubicacion): Promise<{ items: RecursoEmergencia[]; desdeCache: boolean }> {
  try {
    const { data, error } = await supabase().rpc("recursos_cercanos", { p_lat: ubicacion.lat, p_lng: ubicacion.lng, p_radio_m: 15000 });
    if (error) throw error;
    const items = (data ?? []) as RecursoEmergencia[];
    await db.recursos.clear();
    await db.recursos.bulkPut(items);
    return { items, desdeCache: false };
  } catch (e) {
    if (!esErrorDeRed(e)) throw e;
    const items = (await db.recursos.orderBy("orden").toArray()).map((r) => ({
      ...r,
      distancia_m: r.lat != null && r.lng != null ? distanciaM(ubicacion, { lat: r.lat, lng: r.lng }) : null,
    }));
    return { items, desdeCache: true };
  }
}
