/**
 * Sismos reales desde catálogos públicos (USGS + EMSC). Lógica PURA, sin red ni dependencias:
 * la usan el script de ingesta del servidor (scripts/sismos.mjs) y las pruebas.
 *
 * Regla de oro: un sismo solo activa el modo emergencia si pasa TODOS estos filtros.
 *  1. es un terremoto (no explosión/cantera), con magnitud y coordenadas válidas
 *  2. cae dentro de la zona de cobertura configurada
 *  3. es relevante: M ≥ 5,0 y poco profundo (≤ 70 km), o M ≥ 6,0 a cualquier profundidad
 *  4. está CONFIRMADO: lo revisó un analista del USGS, o dos catálogos independientes coinciden
 *     en hora (±2 min), lugar (≤ 150 km) y magnitud (±0,8)
 * Esto evita los "sismos fantasma" de las detecciones automáticas aisladas.
 *
 * Importante: esto NO es una alerta temprana. Los catálogos publican con minutos de retraso.
 */

export interface Sismo {
  /** id estable: "usgs:us7000abcd" o "emsc:20261108_0000084" */
  id: string;
  fuente: "usgs" | "emsc";
  mag: number;
  lat: number;
  lng: number;
  /** profundidad en km (puede faltar) */
  prof: number | null;
  /** epoch ms */
  t: number;
  lugar: string;
  /** USGS: "reviewed" = revisado por un analista; "automatic" = sin revisar. EMSC no lo informa. */
  revisado: boolean;
}

export interface Zona {
  nombre: string;
  latMin: number;
  latMax: number;
  lngMin: number;
  lngMax: number;
}

/** Perú y alrededores (incluye mar frente a la costa y fronteras cercanas). */
export const ZONA_PERU: Zona = { nombre: "Perú", latMin: -19.5, latMax: 0.5, lngMin: -82.5, lngMax: -67.5 };

export const MAG_MINIMA = 5.0;
export const MAG_PROFUNDO = 6.0;
export const PROF_MAX_KM = 70;
export const COINCIDE_SEG = 120;
export const COINCIDE_KM = 150;
export const COINCIDE_MAG = 0.8;

const R_KM = 6371;
const rad = (g: number) => (g * Math.PI) / 180;

export function distanciaKm(aLat: number, aLng: number, bLat: number, bLng: number): number {
  const dLat = rad(bLat - aLat);
  const dLng = rad(bLng - aLng);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(aLat)) * Math.cos(rad(bLat)) * Math.sin(dLng / 2) ** 2;
  return 2 * R_KM * Math.asin(Math.min(1, Math.sqrt(h)));
}

const num = (v: unknown): number | null => (typeof v === "number" && Number.isFinite(v) ? v : null);

/** USGS GeoJSON (feed "summary") → Sismo[]; ignora todo lo que no sea un terremoto bien formado. */
export function parsearUSGS(geojson: unknown): Sismo[] {
  const out: Sismo[] = [];
  const feats = (geojson as { features?: unknown[] } | null)?.features;
  if (!Array.isArray(feats)) return out;
  for (const f of feats as Array<Record<string, unknown>>) {
    if (f === null || typeof f !== "object") continue;
    const p = (f.properties ?? {}) as Record<string, unknown>;
    const c = ((f.geometry ?? {}) as { coordinates?: unknown[] }).coordinates;
    const mag = num(p.mag);
    const t = num(p.time);
    const lng = num(c?.[0]);
    const lat = num(c?.[1]);
    if (typeof f.id !== "string" || mag === null || t === null || lat === null || lng === null) continue;
    if (p.type !== undefined && p.type !== "earthquake") continue; // explosión, cantera, etc.
    if (Math.abs(lat) > 90 || Math.abs(lng) > 180) continue;
    out.push({
      id: `usgs:${f.id}`,
      fuente: "usgs",
      mag,
      lat,
      lng,
      prof: num(c?.[2]),
      t,
      lugar: typeof p.place === "string" ? p.place : "",
      revisado: p.status === "reviewed",
    });
  }
  return out;
}

/** EMSC (seismicportal FDSN, format=json) → Sismo[]. `evtype` "ke" = terremoto conocido. */
export function parsearEMSC(geojson: unknown): Sismo[] {
  const out: Sismo[] = [];
  const feats = (geojson as { features?: unknown[] } | null)?.features;
  if (!Array.isArray(feats)) return out;
  for (const f of feats as Array<Record<string, unknown>>) {
    if (f === null || typeof f !== "object") continue;
    const p = (f.properties ?? {}) as Record<string, unknown>;
    const mag = num(p.mag);
    const lat = num(p.lat);
    const lng = num(p.lon);
    const t = typeof p.time === "string" ? Date.parse(p.time) : NaN;
    const id = typeof p.unid === "string" ? p.unid : typeof f.id === "string" ? f.id : null;
    if (id === null || mag === null || lat === null || lng === null || !Number.isFinite(t)) continue;
    if (p.evtype !== undefined && p.evtype !== "ke") continue;
    if (Math.abs(lat) > 90 || Math.abs(lng) > 180) continue;
    out.push({
      id: `emsc:${id}`,
      fuente: "emsc",
      mag,
      lat,
      lng,
      prof: num(p.depth) === null ? null : Math.abs(num(p.depth) as number),
      t,
      lugar: typeof p.flynn_region === "string" ? p.flynn_region : "",
      revisado: false,
    });
  }
  return out;
}

export function enZona(s: Sismo, z: Zona): boolean {
  return s.lat >= z.latMin && s.lat <= z.latMax && s.lng >= z.lngMin && s.lng <= z.lngMax;
}

/** ¿Un sismo de este tamaño y profundidad merece activar el modo emergencia? */
export function esRelevante(s: Sismo): boolean {
  if (s.mag >= MAG_PROFUNDO) return true;
  if (s.mag < MAG_MINIMA) return false;
  // sin profundidad conocida no asumimos que sea superficial
  return s.prof !== null && s.prof <= PROF_MAX_KM;
}

/** ¿Dos reportes (de catálogos distintos) describen el mismo terremoto? */
export function coinciden(a: Sismo, b: Sismo): boolean {
  if (a.fuente === b.fuente) return false;
  return (
    Math.abs(a.t - b.t) <= COINCIDE_SEG * 1000 &&
    distanciaKm(a.lat, a.lng, b.lat, b.lng) <= COINCIDE_KM &&
    Math.abs(a.mag - b.mag) <= COINCIDE_MAG
  );
}

export interface SismoConfirmado extends Sismo {
  /** catálogos que lo respaldan (p. ej. ["usgs","emsc"]) */
  fuentes: Array<"usgs" | "emsc">;
  /** "revisado" = analista USGS; "cruzado" = dos catálogos coinciden */
  confirmacion: "revisado" | "cruzado" | "ambos";
}

/**
 * Aplica TODOS los filtros y devuelve solo los sismos confirmados y relevantes en la zona.
 * Cuando hay dos reportes del mismo evento se queda con el del USGS (magnitud/profundidad de referencia).
 */
export function sismosConfirmados(usgs: Sismo[], emsc: Sismo[], zona: Zona = ZONA_PERU): SismoConfirmado[] {
  const out: SismoConfirmado[] = [];

  for (const u of usgs) {
    if (!enZona(u, zona)) continue;
    const par = emsc.find((e) => coinciden(u, e));
    const confirmado = u.revisado || !!par;
    if (!confirmado) continue;
    // la relevancia se mide con el dato del USGS; si falta profundidad, la del par
    const base: Sismo = u.prof === null && par ? { ...u, prof: par.prof } : u;
    if (!esRelevante(base)) continue;
    out.push({
      ...base,
      fuentes: par ? ["usgs", "emsc"] : ["usgs"],
      confirmacion: u.revisado && par ? "ambos" : u.revisado ? "revisado" : "cruzado",
    });
  }

  // Un reporte de EMSC sin par en USGS NO activa nada: solo se usa para confirmar eventos del USGS.
  return out.sort((a, b) => b.t - a.t);
}

/** Radio de afectación estimado (m): ~40 km para M5, ~100 km (tope de la BD) para M6+. */
export function radioMetros(mag: number): number {
  const km = 40 * Math.pow(10, 0.4 * (mag - 5));
  return Math.round(Math.min(100, Math.max(15, km)) * 1000);
}

export function tituloSismo(s: Sismo): string {
  const lugar = s.lugar ? ` · ${s.lugar}` : "";
  return `Sismo M${s.mag.toFixed(1)}${lugar}`.slice(0, 120);
}

export function descripcionSismo(s: SismoConfirmado, ahora = Date.now()): string {
  const hace = Math.max(0, Math.round((ahora - s.t) / 60000));
  const fuentes = s.fuentes.map((f) => f.toUpperCase()).join(" + ");
  const prof = s.prof === null ? "" : `, profundidad ${Math.round(s.prof)} km`;
  const conf = s.confirmacion === "revisado" ? "revisado por un analista" : s.confirmacion === "ambos" ? "revisado y confirmado por dos catálogos" : "confirmado por dos catálogos";
  return `Magnitud ${s.mag.toFixed(1)}${prof}. Registrado hace ${hace} min por ${fuentes} (${conf}). Aviso informativo: no es una alerta temprana. Si sentiste el sismo, reporta tu situación.`;
}
