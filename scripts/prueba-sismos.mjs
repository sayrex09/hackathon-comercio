// Pruebas de la ingesta de sismos. Uso:  node scripts/prueba-sismos.mjs
//  1) Lógica pura (filtros, confirmación cruzada, falsos positivos) con eventos sintéticos
//  2) Servidor real (Supabase local): ingesta, idempotencia, réplicas, cierre, y que un vecino NO pueda crear emergencias
import { execSync } from "node:child_process";
import { readFileSync } from "node:fs";
import { createClient } from "@supabase/supabase-js";
import { cargarTS } from "./_ts.mjs";

const S = await cargarTS("../src/lib/sismos-fuentes.ts");
const { ejecutar } = await import("./sismos.mjs");
const res = [];
const check = (n, ok, d = "") => { res.push(ok); console.log(`${ok ? "✅" : "❌"} ${n}${d ? " — " + d : ""}`); };

const ahora = Date.now();
const u = (o = {}) => ({ id: "usgs:x" + Math.random().toString(36).slice(2, 8), fuente: "usgs", mag: 6.1, lat: -12.0, lng: -77.2, prof: 30, t: ahora - 300e3, lugar: "20 km W of Callao, Peru", revisado: false, ...o });
const e = (o = {}) => ({ id: "emsc:" + Math.random().toString(36).slice(2, 8), fuente: "emsc", mag: 6.0, lat: -12.05, lng: -77.25, prof: 28, t: ahora - 290e3, lugar: "NEAR COAST OF CENTRAL PERU", revisado: false, ...o });
const conf = (us, es) => S.sismosConfirmados(us, es);

console.log("== Lógica de filtros ==");
check("USGS automático AISLADO no activa nada (posible sismo fantasma)", conf([u()], []).length === 0);
check("EMSC aislado no activa nada", conf([], [e()]).length === 0);
check("USGS + EMSC coinciden → confirmado (cruzado)", conf([u()], [e()]).length === 1 && conf([u()], [e()])[0].confirmacion === "cruzado");
check("USGS revisado por analista → confirmado solo", conf([u({ revisado: true })], [])[0]?.confirmacion === "revisado");
check("revisado + cruzado → 'ambos'", conf([u({ revisado: true })], [e()])[0]?.confirmacion === "ambos");
check("magnitud 4.9 → descartado", conf([u({ mag: 4.9, revisado: true })], []).length === 0);
check("M5.0 superficial → activa", conf([u({ mag: 5.0, revisado: true })], []).length === 1);
check("M5.4 profundo (150 km) → descartado (no se siente)", conf([u({ mag: 5.4, prof: 150, revisado: true })], []).length === 0);
check("M6.2 profundo (150 km) → activa", conf([u({ mag: 6.2, prof: 150, revisado: true })], []).length === 1);
check("M5.5 sin profundidad → descartado (no se asume superficial)", conf([u({ mag: 5.5, prof: null, revisado: true })], []).length === 0);
check("M5.5 sin profundidad pero el par EMSC la informa → activa", conf([u({ mag: 5.5, prof: null })], [e({ mag: 5.4, prof: 20 })]).length === 1);
check("fuera de la zona (Japón) → descartado", conf([u({ lat: 35, lng: 139, revisado: true })], []).length === 0);
check("pares lejanos (400 km) no se confirman entre sí", conf([u()], [e({ lat: -8.5, lng: -75 })]).length === 0);
check("pares con 10 min de diferencia no se confirman", conf([u()], [e({ t: ahora - 900e3 })]).length === 0);
check("pares con magnitud muy distinta (6.1 vs 4.8) no se confirman", conf([u()], [e({ mag: 4.8 })]).length === 0);
check("dos reportes del MISMO catálogo no se confirman entre sí", conf([u()], [e({ fuente: "usgs" })]).length === 0);
check("parsearUSGS ignora explosiones y basura", S.parsearUSGS({ features: [
  { id: "a", properties: { mag: 5.5, time: 1, type: "quarry blast", status: "reviewed" }, geometry: { coordinates: [-77, -12, 10] } },
  { id: "b", properties: { mag: null, time: 1 }, geometry: { coordinates: [-77, -12, 10] } },
  { id: 3, properties: {}, geometry: {} }, null] }).length === 0);
check("parsear entradas inválidas no lanza", S.parsearUSGS(null).length === 0 && S.parsearEMSC("x").length === 0 && S.parsearEMSC({ features: [{}] }).length === 0);
check("radio: M5→40 km, M6→tope 100 km, M8→tope", S.radioMetros(5) === 40000 && S.radioMetros(6) === 100000 && S.radioMetros(8) === 100000 && S.radioMetros(5.5) > 40000);
// aleatorio: 20 000 eventos sin respaldo cruzado ni revisión jamás pueden activar
let fugas = 0;
for (let i = 0; i < 20000; i++) {
  const a = u({ mag: 5 + Math.random() * 4, lat: -19 + Math.random() * 19, lng: -82 + Math.random() * 14, prof: Math.random() * 600 });
  const lejos = e({ lat: a.lat + 3, lng: a.lng + 3, mag: a.mag });
  if (conf([a], [lejos]).length) fugas++;
}
check("20 000 USGS automáticos sin par cercano: 0 activaciones", fugas === 0, `${fugas} fugas`);

console.log("\n== Servidor (Supabase local) ==");
const env = Object.fromEntries(execSync("npx supabase status -o env 2>/dev/null", { encoding: "utf8" }).split("\n").filter((l) => /^[A-Z_]+=/.test(l)).map((l) => [l.split("=")[0], l.slice(l.indexOf("=") + 1).replace(/^"|"$/g, "")]));
const loc = Object.fromEntries(readFileSync(new URL("../.env.local", import.meta.url), "utf8").split("\n").filter((l) => /^[A-Z_]+=/.test(l)).map((l) => [l.split("=")[0], l.slice(l.indexOf("=") + 1)]));
const admin = createClient(env.API_URL, env.SERVICE_ROLE_KEY, { auth: { persistSession: false } });
const rpc = (fn, a) => admin.rpc(fn, a);
const sql = (q) => execSync(`docker exec -i supabase_db_hackathon-comercio psql -U postgres -At -c "${q}"`, { encoding: "utf8" }).trim();
const ID = "usgs:prueba" + Date.now();
const silencio = () => {};
const feeds = (usgs, emsc) => async (url) => url.includes("usgs") ? { features: usgs } : { features: emsc };
const fu = (id, extra = {}) => ({ id, properties: { mag: 6.4, time: ahora - 240e3, type: "earthquake", status: "automatic", place: "30 km SW of Callao, Peru", ...extra }, geometry: { coordinates: [-77.3, -12.2, 25] } });
const fe = (id) => ({ properties: { unid: id, mag: 6.3, lat: -12.22, lon: -77.28, depth: 24, time: new Date(ahora - 235e3).toISOString(), evtype: "ke", flynn_region: "NEAR COAST OF CENTRAL PERU" } });
const idPrueba = ID.slice(5);

try {
  // el estado previo (la emergencia demo de Lima) puede cubrir el epicentro → se desactiva durante la prueba y se restaura al final
  const previas = sql("select string_agg(id::text, ',') from emergencias where activa").split(",").filter(Boolean);
  sql("update emergencias set activa=false where activa");

  let r = await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba)], []), log: silencio });
  check("USGS automático solo → no crea emergencia", Number(sql(`select count(*) from emergencias where fuente_id='${ID}'`)) === 0 && r.confirmados.length === 0);

  r = await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba)], [fe("20261108_9999999")]), log: silencio });
  check("USGS + EMSC → crea 1 emergencia automática", Number(sql(`select count(*) from emergencias where fuente_id='${ID}' and activa and tipo='sismo' and origen='sismo_auto'`)) === 1);
  check("emergencia_activa_en la devuelve a un vecino en Lima", await (async () => {
    const c = createClient(loc.NEXT_PUBLIC_SUPABASE_URL, loc.NEXT_PUBLIC_SUPABASE_ANON_KEY);
    const { data } = await c.rpc("emergencia_activa_en", { p_lat: -12.1196, p_lng: -77.03 });
    return data?.[0]?.titulo?.startsWith("Sismo M6.4");
  })());
  await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba)], [fe("20261108_9999999")]), log: silencio });
  await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba)], [fe("20261108_9999999")]), log: silencio });
  check("repetir la ingesta es idempotente (sigue 1 sola)", Number(sql(`select count(*) from emergencias where fuente_id='${ID}'`)) === 1);

  // réplica: otro evento confirmado cercano NO crea una segunda emergencia
  const rep = "replica" + Date.now();
  await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba), fu(rep, { mag: 5.2 })], [fe("20261108_9999999"), { properties: { ...fe("20261108_9999998").properties, mag: 5.1 } }]), log: silencio });
  check("réplica cercana no duplica la emergencia", Number(sql("select count(*) from emergencias where activa and tipo='sismo'")) === 1);

  // si el catálogo FALLA, no se cierra nada por ausencia
  await ejecutar({ rpc, traerJSON: async (url) => { if (url.includes("seismicportal")) throw new Error("caído"); return { features: [] }; }, log: silencio });
  check("EMSC caído: NO cierra la emergencia por ausencia", sql(`select activa from emergencias where fuente_id='${ID}'`) === "t");

  // un moderador la cerró a mano → una nueva ingesta NO la reabre
  sql(`update emergencias set activa=false, cerrado_en=now() where fuente_id='${ID}'`);
  await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba)], [fe("20261108_9999999")]), log: silencio });
  check("cerrada a mano: no se reabre", sql(`select activa from emergencias where fuente_id='${ID}'`) === "f");
  sql(`update emergencias set activa=true, cerrado_en=null where fuente_id='${ID}'`);

  // catálogos sanos y el sismo ya no figura (retirado) → se cierra
  await ejecutar({ rpc, traerJSON: feeds([], []), log: silencio });
  check("sismo retirado con ambos catálogos sanos → se cierra", sql(`select activa from emergencias where fuente_id='${ID}'`) === "f");

  // vencida (> 48 h) → se cierra aunque siga figurando
  sql(`update emergencias set activa=true, cerrado_en=null, creado_en=now()-interval '49 hours' where fuente_id='${ID}'`);
  await ejecutar({ rpc, traerJSON: feeds([fu(idPrueba)], [fe("20261108_9999999")]), log: silencio });
  check("vencida (>48 h) → se cierra", sql(`select activa from emergencias where fuente_id='${ID}'`) === "f");

  // seguridad
  const an = createClient(loc.NEXT_PUBLIC_SUPABASE_URL, loc.NEXT_PUBLIC_SUPABASE_ANON_KEY);
  const { data: s } = await an.auth.signInAnonymously();
  const args = { p_fuente_id: "usgs:hack", p_mag: 7, p_lat: -12, p_lng: -77, p_titulo: "falso", p_descripcion: "x", p_radio_m: 5000, p_confirmado: true, p_fuentes: ["usgs"] };
  const a1 = await an.rpc("ingestar_sismo", args);
  check("un vecino (authenticated) NO puede llamar ingestar_sismo", !!a1.error && !!s.user, a1.error?.message);
  const a2 = await createClient(loc.NEXT_PUBLIC_SUPABASE_URL, loc.NEXT_PUBLIC_SUPABASE_ANON_KEY).rpc("ingestar_sismo", args);
  check("anónimo NO puede llamar ingestar_sismo", !!a2.error);
  const a3 = await admin.rpc("ingestar_sismo", { ...args, p_confirmado: false });
  check("la función rechaza sismo sin confirmar aunque se la llame con permiso", !!a3.error, a3.error?.message);
  const a4 = await admin.rpc("ingestar_sismo", { ...args, p_mag: 4.2 });
  check("la función rechaza M<5 aunque se la llame con permiso", !!a4.error, a4.error?.message);
  const a5 = await an.from("emergencias").insert({ titulo: "x", tipo: "sismo", centro: "POINT(-77 -12)" });
  check("un vecino NO puede insertar emergencias directamente", !!a5.error);

  sql(`delete from emergencias where origen='sismo_auto'`);
  if (previas.length) sql(`update emergencias set activa=true where id in ('${previas.join("','")}')`);
} catch (err) {
  check("servidor", false, err.message);
}
console.log(`\n${res.filter(Boolean).length}/${res.length} OK`);
process.exit(res.every(Boolean) ? 0 : 1);
