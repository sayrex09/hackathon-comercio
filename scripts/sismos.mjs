// Ingesta de sismos reales (USGS + EMSC) → emergencias automáticas en Supabase.
//
//   SUPABASE_URL=… SUPABASE_SERVICE_ROLE_KEY=… node scripts/sismos.mjs [--dry]
//
// Pensado para correr cada 5 minutos (cron del servidor, GitHub Actions, etc.). Es idempotente.
// La service_role key NUNCA va en la app ni en NEXT_PUBLIC_*: solo en el servidor que ejecuta esto.
// Variables opcionales: SISMOS_ZONA="latMin,latMax,lngMin,lngMax" (por defecto, Perú).
import { createClient } from "@supabase/supabase-js";
import { cargarTS } from "./_ts.mjs";

const { parsearUSGS, parsearEMSC, sismosConfirmados, radioMetros, tituloSismo, descripcionSismo, ZONA_PERU } = await cargarTS("../src/lib/sismos-fuentes.ts");

const USGS_URL = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/4.5_day.geojson";
const emscUrl = () => `https://www.seismicportal.eu/fdsnws/event/1/query?format=json&minmag=4.5&orderby=time&limit=300&starttime=${new Date(Date.now() - 36 * 3600e3).toISOString().slice(0, 19)}`;

async function traer(url) {
  const r = await fetch(url, { signal: AbortSignal.timeout(20000), headers: { "User-Agent": "ayni-sismos/1.0" } });
  if (!r.ok) throw new Error(`${url} → HTTP ${r.status}`);
  return r.json();
}

export function zonaDeEntorno(env = process.env) {
  if (!env.SISMOS_ZONA) return ZONA_PERU;
  const [latMin, latMax, lngMin, lngMax] = env.SISMOS_ZONA.split(",").map(Number);
  if ([latMin, latMax, lngMin, lngMax].some((n) => !Number.isFinite(n))) throw new Error("SISMOS_ZONA inválida");
  return { nombre: "personalizada", latMin, latMax, lngMin, lngMax };
}

/** Un ciclo completo. `rpc` y `traerJSON` se inyectan para poder probarlo. */
export async function ejecutar({ rpc, traerJSON = traer, zona = zonaDeEntorno(), dry = false, log = console.log } = {}) {
  let usgs = [], emsc = [];
  let usgsOk = true, emscOk = true;
  try { usgs = parsearUSGS(await traerJSON(USGS_URL)); } catch (e) { usgsOk = false; log(`⚠ USGS no disponible: ${e.message}`); }
  try { emsc = parsearEMSC(await traerJSON(emscUrl())); } catch (e) { emscOk = false; log(`⚠ EMSC no disponible: ${e.message}`); }

  // Sin USGS no hay nada que activar. Con EMSC caído solo valen los sismos "revisados" por el USGS.
  const confirmados = sismosConfirmados(usgs, emsc, zona);
  log(`USGS ${usgs.length} · EMSC ${emsc.length} · confirmados y relevantes en ${zona.nombre}: ${confirmados.length}`);

  const creadas = [];
  for (const s of confirmados) {
    const args = {
      p_fuente_id: s.id, p_mag: s.mag, p_lat: s.lat, p_lng: s.lng,
      p_titulo: tituloSismo(s), p_descripcion: descripcionSismo(s), p_radio_m: radioMetros(s.mag),
      p_confirmado: true, p_fuentes: s.fuentes,
    };
    log(`${dry ? "[dry] " : ""}→ ${args.p_titulo} (${s.confirmacion}, radio ${Math.round(args.p_radio_m / 1000)} km)`);
    if (!dry) {
      const { data, error } = await rpc("ingestar_sismo", args);
      if (error) throw new Error(`ingestar_sismo: ${error.message}`);
      creadas.push(data);
    }
  }

  // Cerrar las retiradas / vencidas. Solo se puede decidir "retirada" si AMBOS catálogos respondieron;
  // si uno falló, no se cierra nada por ausencia (evita cerrar una emergencia real por una caída de red).
  if (!dry) {
    const { data, error } = await rpc("cerrar_sismos_auto", { p_vigentes: confirmados.map((s) => s.id), p_catalogo_ok: usgsOk && emscOk });
    if (error) throw new Error(`cerrar_sismos_auto: ${error.message}`);
    if (data) log(`cerradas ${data} emergencia(s) automática(s)`);
  }
  return { confirmados, creadas, usgsOk, emscOk };
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const dry = process.argv.includes("--dry");
  const { SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY } = process.env;
  if (!dry && (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY)) {
    console.error("Faltan SUPABASE_URL y SUPABASE_SERVICE_ROLE_KEY (usa --dry para solo ver qué haría).");
    process.exit(2);
  }
  const sb = dry ? null : createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, { auth: { persistSession: false } });
  try {
    await ejecutar({ rpc: (fn, args) => sb.rpc(fn, args), dry });
  } catch (e) {
    console.error("❌", e.message);
    process.exit(1);
  }
}
