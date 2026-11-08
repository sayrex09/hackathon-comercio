import { kvGet, kvSet } from "@/lib/db";
import type { Emergencia } from "@/lib/publicaciones";
import type { Ubicacion } from "@/lib/geo";

/**
 * Emergencia LOCAL: la persona confirmó en su propio celular que sintió un sismo. Vive solo en este
 * teléfono (IndexedDB), sin servidor ni internet. Enciende el modo emergencia (panel SOS, Nearby,
 * banner) hasta que la persona la termine o pasen 6 horas. NO crea nada en el servidor: así nadie puede
 * disparar una emergencia pública falsa. Si luego el servidor confirma un sismo real, ese manda.
 */
export interface EmergenciaLocal {
  desde: number;
  expira: number;
  lat: number;
  lng: number;
  origen: "detector" | "manual";
}

const KEY = "emergencia_local";
export const DURACION_LOCAL_MS = 6 * 3600e3;

export async function leerEmergenciaLocal(ahora = Date.now()): Promise<EmergenciaLocal | null> {
  const e = await kvGet<EmergenciaLocal | null>(KEY);
  if (!e || typeof e.expira !== "number" || e.expira <= ahora) {
    if (e) await kvSet(KEY, null);
    return null;
  }
  return e;
}

export async function guardarEmergenciaLocal(u: Ubicacion, origen: EmergenciaLocal["origen"] = "detector", ahora = Date.now()): Promise<EmergenciaLocal> {
  const e: EmergenciaLocal = { desde: ahora, expira: ahora + DURACION_LOCAL_MS, lat: u.lat, lng: u.lng, origen };
  await kvSet(KEY, e);
  return e;
}

export async function borrarEmergenciaLocal(): Promise<void> {
  await kvSet(KEY, null);
}

/** Forma compatible con la emergencia del servidor para que el resto de la app no cambie. */
export function comoEmergencia(l: EmergenciaLocal): Emergencia {
  return {
    id: `local-${l.desde}`,
    titulo: "Posible sismo (confirmado en este celular)",
    tipo: "sismo",
    descripcion: "Sentiste una sacudida y activaste el modo emergencia en este celular. No hay confirmación oficial todavía. Reporta tu situación y ayuda a tus vecinos.",
    lat: l.lat,
    lng: l.lng,
    radio_m: 3000,
    creado_en: new Date(l.desde).toISOString(),
    distancia_m: 0,
  };
}

export const esEmergenciaLocal = (e: Emergencia | null): boolean => !!e && e.id.startsWith("local-");
