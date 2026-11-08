"use client";

import { Capacitor, registerPlugin, type PluginListenerHandle } from "@capacitor/core";
import { kvGet, kvSet } from "@/lib/db";
import { DetectorSismo, type EventoSacudida } from "@/lib/detector-sismo";

/**
 * En la app Android la vigilancia la hace un SERVICIO NATIVO en primer plano (SismoService.java), que sigue
 * leyendo el acelerómetro con la pantalla apagada y pregunta con una notificación. Aquí solo se conecta.
 * En el navegador/PWA se usa DeviceMotion (solo con la página visible).
 */
interface EstadoNativo {
  activo: boolean;
  activado: boolean;
  notificaciones: boolean;
  armado: boolean;
  rms: number;
  fondo: number;
}
interface AyniSismoPlugin {
  iniciar(): Promise<EstadoNativo>;
  detener(): Promise<EstadoNativo>;
  estado(): Promise<EstadoNativo>;
  perturbar(): Promise<void>;
  consumirAccion(): Promise<{ accion: "si" | "pregunta" | null }>;
  ajustesBateria(): Promise<void>;
  addListener(ev: "sacudida", fn: (d: { rms: number; pico: number; duracion: number }) => void): Promise<PluginListenerHandle>;
  addListener(ev: "lectura", fn: (d: { rms: number; fondo: number; armado: boolean }) => void): Promise<PluginListenerHandle>;
}
const nativo = () => typeof window !== "undefined" && Capacitor.isNativePlatform();
let plugin: AyniSismoPlugin | null = null;
const nativoPlugin = () => (plugin ??= registerPlugin<AyniSismoPlugin>("AyniSismo"));

/**
 * Conecta el acelerómetro del celular (DeviceMotion) con el detector. Singleton de módulo.
 * Solo propone: la UI pide confirmación. Solo funciona con la app visible.
 */
export interface EstadoDetector {
  /** hay sensor y está escuchando */
  activo: boolean;
  /** el sensor existe pero aún no llegan datos / el usuario lo apagó / falta permiso */
  motivo: "ok" | "sin-sensor" | "apagado" | "permiso" | "sin-datos" | "oculto";
  armado: boolean;
  rms: number;
  fondo: number;
  descarte: string;
  /** vigilancia en segundo plano (servicio Android) en vez de DeviceMotion */
  nativo: boolean;
  /** Android 13+: sin permiso de notificaciones no puede preguntar en segundo plano */
  notificaciones: boolean;
}

const KEY_ACTIVADO = "detector_sismo_activado";
const detector = new DetectorSismo();
const oyentes = new Set<() => void>();
const alProponer = new Set<(e: EventoSacudida) => void>();
/** la persona tocó un botón de la notificación: "si" = ya confirmó; "pregunta" = abrir el diálogo */
const alAccion = new Set<(a: "si" | "pregunta") => void>();
export function alTocarNotificacion(f: (a: "si" | "pregunta") => void) {
  alAccion.add(f);
  return () => {
    alAccion.delete(f);
  };
}
let estado: EstadoDetector = { activo: false, motivo: "apagado", armado: false, rms: 0, fondo: 0, descarte: "", nativo: false, notificaciones: true };
let escuchando = false;
let ultMuestraMs = 0;
let ultNotificado = 0;

function emitir(parcial: Partial<EstadoDetector>) {
  estado = { ...estado, ...parcial };
  oyentes.forEach((f) => f());
}

export const leerEstado = () => estado;
export function suscribir(f: () => void) {
  oyentes.add(f);
  return () => {
    oyentes.delete(f);
  };
}
export function alProponerSacudida(f: (e: EventoSacudida) => void) {
  alProponer.add(f);
  return () => {
    alProponer.delete(f);
  };
}

export const hayAcelerometro = () => typeof window !== "undefined" && "DeviceMotionEvent" in window;
/** iOS exige un permiso explícito pedido desde un gesto del usuario */
const necesitaPermiso = () => typeof window !== "undefined" && typeof (window.DeviceMotionEvent as unknown as { requestPermission?: unknown })?.requestPermission === "function";

function alMovimiento(ev: DeviceMotionEvent) {
  if (document.visibilityState !== "visible") return;
  const a = ev.accelerationIncludingGravity;
  if (!a || a.x == null || a.y == null || a.z == null) return;
  const t = performance.now();
  ultMuestraMs = Date.now();
  const e = detector.push({ t, x: a.x, y: a.y, z: a.z });
  // actualización de la lectura en vivo ~4 veces por segundo, sin saturar a React
  if (t - ultNotificado > 250) {
    ultNotificado = t;
    emitir({ activo: true, motivo: "ok", armado: detector.ultimo.armado, rms: detector.ultimo.rms, fondo: detector.ultimo.fondo, descarte: detector.descarte });
  }
  if (e) {
    detector.enfriar(t); // si la persona descarta, no insistir pronto
    alProponer.forEach((f) => f(e));
  }
}

/** tocar la pantalla / teclear = el celular se está usando: desarmar 10 s */
function alInteractuar() {
  detector.perturbar(performance.now());
}
const alVolver = () => {
  if (document.visibilityState === "visible") detector.perturbar(performance.now());
};

let manejadoresNativos: PluginListenerHandle[] = [];
let ultPerturbo = 0;
let ganchosNativos = false;

async function leerAccionPendiente() {
  try {
    const { accion } = await nativoPlugin().consumirAccion();
    if (accion) alAccion.forEach((f) => f(accion));
  } catch {
    /* sin plugin */
  }
}

async function iniciarNativo(): Promise<void> {
  if (escuchando) return;
  const p = nativoPlugin();
  try {
    manejadoresNativos = [
      await p.addListener("sacudida", (d) => alProponer.forEach((f) => f({ t: performance.now(), rms: d.rms, pico: d.pico, duracion: d.duracion }))),
      await p.addListener("lectura", (d) => emitir({ armado: d.armado, rms: d.rms, fondo: d.fondo })),
    ];
    const st = await p.iniciar();
    escuchando = true;
    emitir({ nativo: true, activo: st.activo, motivo: "ok", armado: st.armado, rms: st.rms, fondo: st.fondo, notificaciones: st.notificaciones });
    if (!ganchosNativos) {
      ganchosNativos = true;
      // tocar la pantalla de la app = el celular se usa: no armar (el servicio no ve los toques dentro de la app)
      const tocar = () => {
        const t = Date.now();
        if (t - ultPerturbo > 1000) {
          ultPerturbo = t;
          void p.perturbar().catch(() => {});
        }
      };
      for (const n of ["pointerdown", "touchstart", "keydown", "wheel"] as const) window.addEventListener(n, tocar, { passive: true });
      document.addEventListener("visibilitychange", () => {
        if (document.visibilityState === "visible") {
          void leerAccionPendiente();
          void p.estado().then((e) => emitir({ activo: e.activo, notificaciones: e.notificaciones })).catch(() => {});
        }
      });
    }
    // la persona pudo tocar un botón de la notificación mientras la app estaba cerrada
    void leerAccionPendiente();
  } catch {
    emitir({ nativo: true, activo: false, motivo: "sin-sensor" });
  }
}

export async function iniciarDetector(opts: { pedirPermiso?: boolean } = {}): Promise<void> {
  if (typeof window === "undefined" || escuchando) return;
  if ((await kvGet<boolean>(KEY_ACTIVADO)) === false) {
    emitir({ activo: false, motivo: "apagado", nativo: nativo() });
    return;
  }
  if (nativo()) {
    await iniciarNativo();
    return;
  }
  if (!hayAcelerometro()) {
    emitir({ activo: false, motivo: "sin-sensor" });
    return;
  }
  if (necesitaPermiso()) {
    if (!opts.pedirPermiso) {
      emitir({ activo: false, motivo: "permiso" });
      return;
    }
    try {
      const r = await (window.DeviceMotionEvent as unknown as { requestPermission: () => Promise<string> }).requestPermission();
      if (r !== "granted") {
        emitir({ activo: false, motivo: "permiso" });
        return;
      }
    } catch {
      emitir({ activo: false, motivo: "permiso" });
      return;
    }
  }
  window.addEventListener("devicemotion", alMovimiento);
  for (const n of ["pointerdown", "touchstart", "keydown", "wheel"] as const) window.addEventListener(n, alInteractuar, { passive: true });
  document.addEventListener("visibilitychange", alVolver);
  escuchando = true;
  detector.perturbar(performance.now());
  emitir({ activo: true, motivo: "sin-datos" });
  // si en 4 s no llega ni una muestra (escritorio sin sensor), avisarlo
  setTimeout(() => {
    if (escuchando && Date.now() - ultMuestraMs > 4000) emitir({ activo: false, motivo: "sin-sensor" });
  }, 4000);
}

export function detenerDetector(): void {
  if (nativo()) {
    void nativoPlugin().detener().catch(() => {});
    manejadoresNativos.forEach((h) => void h.remove());
    manejadoresNativos = [];
    escuchando = false;
    return;
  }
  if (typeof window === "undefined" || !escuchando) return;
  window.removeEventListener("devicemotion", alMovimiento);
  for (const n of ["pointerdown", "touchstart", "keydown", "wheel"] as const) window.removeEventListener(n, alInteractuar);
  document.removeEventListener("visibilitychange", alVolver);
  escuchando = false;
}

/** Interruptor de la persona (se recuerda). */
export async function fijarActivado(on: boolean): Promise<void> {
  await kvSet(KEY_ACTIVADO, on);
  if (on) {
    await iniciarDetector({ pedirPermiso: true });
  } else {
    detenerDetector();
    emitir({ activo: false, motivo: "apagado", armado: false, rms: 0 });
  }
}
export const estaActivado = async () => (await kvGet<boolean>(KEY_ACTIVADO)) !== false;

/** Para probar la pantalla de confirmación sin sacudir el celular. */
export const abrirAjustesBateria = () => (nativo() ? nativoPlugin().ajustesBateria().catch(() => {}) : Promise.resolve());

export function simularSacudida(): void {
  const e: EventoSacudida = { t: performance.now(), rms: 1.2, pico: 2.4, duracion: 4 };
  alProponer.forEach((f) => f(e));
}
