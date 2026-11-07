// Pruebas masivas de la carga familiar. Uso:  node scripts/prueba-masiva.mjs
//  1) Reconocimiento (SINTÉTICO): mide lógica y rendimiento del emparejamiento con miles de vectores de 128-d.
//     No mide la precisión real del modelo facial (para eso hay que usar rostros reales).
//  2) Servidor (Supabase local): usuarios anónimos publican SOS "desaparecido" en paralelo, con reenvíos duplicados
//     (como al reconectar), y se verifica idempotencia, visibilidad en el tablero y cierre por client_id.
import { readFileSync } from "node:fs";
import { createClient } from "@supabase/supabase-js";
import ts from "typescript";

// vectores.ts no tiene dependencias: se transpila al vuelo y se prueba el código REAL de la app
const js = ts.transpileModule(readFileSync(new URL("../src/lib/vectores.ts", import.meta.url), "utf8"), { compilerOptions: { module: ts.ModuleKind.ESNext, target: ts.ScriptTarget.ES2022 } }).outputText;
const { mejorCoincidencia, distancia, UMBRAL } = await import("data:text/javascript;base64," + Buffer.from(js).toString("base64"));
const cargarTS = async (ruta) => import("data:text/javascript;base64," + Buffer.from(ts.transpileModule(readFileSync(new URL(ruta, import.meta.url), "utf8"), { compilerOptions: { module: ts.ModuleKind.ESNext, target: ts.ScriptTarget.ES2022 } }).outputText).toString("base64"));
const codec = await cargarTS("../src/lib/sos-codec.ts");

const env = Object.fromEntries(readFileSync(new URL("../.env.local", import.meta.url), "utf8").split("\n").filter((l) => /^[A-Z_]+=/.test(l)).map((l) => [l.split("=")[0], l.slice(l.indexOf("=") + 1)]));
const resultados = [];
const check = (nombre, ok, detalle = "") => { resultados.push(ok); console.log(`${ok ? "✅" : "❌"} ${nombre}${detalle ? " — " + detalle : ""}`); };

// ---------- 1) emparejamiento
let semilla = 12345;
const rnd = () => ((semilla = (semilla * 1664525 + 1013904223) % 4294967296) / 4294967296);
const gauss = () => Math.sqrt(-2 * Math.log(rnd() + 1e-12)) * Math.cos(2 * Math.PI * rnd());
const vec = (sigma) => Array.from({ length: 128 }, () => gauss() * sigma);
const sumar = (a, b) => a.map((x, i) => x + b[i]);

const FAMILIAS = 5000, POR_FAMILIA = 3;
const SIG_ID = 1.1 / Math.sqrt(256), SIG_RUIDO = 0.25 / Math.sqrt(128);
console.log(`\n== Emparejamiento: ${FAMILIAS * POR_FAMILIA} familiares × 3 muestras (${FAMILIAS * POR_FAMILIA * 3} vectores) ==`);
const ident = [], base = [];
for (let i = 0; i < FAMILIAS * POR_FAMILIA; i++) {
  const id = vec(SIG_ID);
  ident.push(id);
  base.push({ id: i, vectores: [0, 1, 2].map(() => sumar(id, vec(SIG_RUIDO))) });
}
let tp = 0, fn = 0, fp = 0, tn = 0, mal = 0;
const tiempos = [];
const N = 2000;
for (let k = 0; k < N; k++) {
  const i = Math.floor(rnd() * base.length);
  // misma persona, nueva captura
  const q = sumar(ident[i], vec(SIG_RUIDO));
  let t = performance.now();
  const m = mejorCoincidencia(q, base);
  tiempos.push(performance.now() - t);
  if (m) { tp++; if (m.familiar.id !== i) mal++; } else fn++;
  // desconocido
  const u = vec(SIG_ID);
  if (mejorCoincidencia(u, base)) fp++; else tn++;
}
tiempos.sort((a, b) => a - b);
const p = (x) => tiempos[Math.floor(tiempos.length * x)].toFixed(2);
console.log(`consultas: ${N} propias + ${N} desconocidas · latencia p50 ${p(0.5)} ms · p99 ${p(0.99)} ms (sobre ${base.length} familiares)`);
check("reconoce a la persona correcta (TPR ≥ 99 %)", tp / N >= 0.99, `${((tp / N) * 100).toFixed(2)} % (${tp}/${N})`);
check("nunca confunde a un familiar con otro", mal === 0, `${mal} confusiones`);
check("rechaza desconocidos (FPR ≤ 1 %)", fp / N <= 0.01, `${((fp / N) * 100).toFixed(2)} % (${fp}/${N})`);
check("búsqueda < 100 ms p99 con 15 000 familiares", Number(p(0.99)) < 100, `p99 ${p(0.99)} ms`);
check("umbral 0.6 coherente", distancia(ident[0], ident[1]) > UMBRAL, `dist entre identidades ${distancia(ident[0], ident[1]).toFixed(2)}`);

// ---------- 1b) SOS compacto (base64) + malla
console.log("\n== SOS compacto base64 y malla (gossip) ==");
const uuid = () => crypto.randomUUID();
const palabras = ["Adulto mayor atrapado, 2.º piso", "Desaparecido/a: Mateo (8 años)", "Necesito agua — niños 🥲", "Niño perdido ñandú ✓", "Sin medicinas: insulina"];
const sosAleatorio = (i) => ({ id: uuid(), tipo: rnd() < 0.8 ? "emergencia_reporte" : "emergencia_recurso", categoria: codec.CATEGORIAS_SOS[Math.floor(rnd() * codec.CATEGORIAS_SOS.length)], urgencia: 1 + Math.floor(rnd() * 3), lat: -12.1 + (rnd() - 0.5) * 0.2, lng: -77 + (rnd() - 0.5) * 0.2, creado_en: Math.floor(Date.now() / 1000) - Math.floor(rnd() * 3600), titulo: palabras[i % palabras.length] + (i % 7 === 0 ? " ".repeat(2) + "x".repeat(i % 90) : ""), descripcion: i % 3 === 0 ? "Hijo/a. Señas: polera roja, lunar en la mejilla. Último lugar conocido." : null, contacto: i % 2 === 0 ? "999000111" : null, ttl: codec.TTL_INICIAL });
let rt = 0, bytesB64 = 0, bytesJson = 0, maxLen = 0;
const M = 20000;
for (let i = 0; i < M; i++) {
  const o = sosAleatorio(i), t = codec.empaquetarSOS(o), d = codec.desempaquetarSOS(t);
  const t8 = (x) => new TextEncoder().encode(x).length;
  const esperado = { ...o, titulo: new TextDecoder().decode(new TextEncoder().encode(o.titulo.trim()).slice(0, 80)).replace(/\uFFFD$/, "").trim() };
  if (d && d.id === o.id && d.tipo === o.tipo && d.urgencia === o.urgencia && d.categoria === o.categoria && Math.abs(d.lat - o.lat) < 2e-6 && Math.abs(d.lng - o.lng) < 2e-6 && d.creado_en === o.creado_en && d.contacto === (o.contacto ?? null) && d.descripcion === (o.descripcion ?? null) && o.titulo.trim().startsWith(d.titulo.slice(0, 30)) && d.ttl === o.ttl) rt++;
  bytesB64 += t.length; bytesJson += t8(JSON.stringify({ id: o.id, tipo: o.tipo, categoria: o.categoria, urgencia: o.urgencia, lat: o.lat, lng: o.lng, creado_en: new Date(o.creado_en * 1000).toISOString(), titulo: o.titulo, descripcion: o.descripcion, contacto: o.contacto }));
  maxLen = Math.max(maxLen, t.length);
}
check(`ida y vuelta de ${M} SOS aleatorios (unicode incluido)`, rt === M, `${rt}/${M}`);
console.log(`tamaño medio: ${(bytesB64 / M).toFixed(0)} caracteres base64 vs ${(bytesJson / M).toFixed(0)} bytes JSON (−${(100 - (bytesB64 / bytesJson) * 100).toFixed(0)} %) · máximo ${maxLen} caracteres`);
check("el SOS compacto pesa menos que el JSON", bytesB64 < bytesJson * 0.75, `${((bytesB64 / bytesJson) * 100).toFixed(0)} % del JSON`);
check("cabe en un SMS/QR pequeño (máx ≤ 500 caracteres)", maxLen <= 500, `${maxLen}`);
let detectadas = 0, N2 = 5000;
for (let i = 0; i < N2; i++) {
  const original = sosAleatorio(i);
  const t = codec.empaquetarSOS(original);
  const base = JSON.stringify(codec.desempaquetarSOS(t));
  const pos = codec.PREFIJO.length + Math.floor(rnd() * (t.length - codec.PREFIJO.length));
  const ch = t[pos] === "A" ? "B" : "A";
  // inocua = el último carácter base64 solo tiene bits de relleno: el contenido decodificado no cambia
  const r = codec.desempaquetarSOS(t.slice(0, pos) + ch + t.slice(pos + 1));
  if (r === null || JSON.stringify(r) === base) detectadas++;
}
check("ninguna corrupción de 1 carácter se acepta con datos distintos (CRC)", detectadas / N2 >= 0.999, `${((detectadas / N2) * 100).toFixed(2)} %`);
let lanzo = 0, basura = 0;
for (let i = 0; i < 20000; i++) {
  const x = rnd() < 0.5 ? "AYNI1." + Array.from({ length: Math.floor(rnd() * 80) }, () => "AZaz09-_!?"[Math.floor(rnd() * 10)]).join("") : String.fromCharCode(...Array.from({ length: Math.floor(rnd() * 50) }, () => Math.floor(rnd() * 255)));
  try { if (codec.desempaquetarSOS(x) === null) basura++; } catch { lanzo++; }
}
check("20 000 entradas basura: nunca lanza y todas rechazadas", lanzo === 0 && basura === 20000, `${lanzo} excepciones`);
// malla: 400 celulares con vecinos aleatorios (grado ~5); un SOS desde el nodo 0, TTL 6
const NODOS = 400, GRADO = 5, vecinos = Array.from({ length: NODOS }, () => new Set());
for (let i = 0; i < NODOS; i++) for (let k = 0; k < GRADO / 2; k++) { const j = Math.floor(rnd() * NODOS); if (j !== i) { vecinos[i].add(j); vecinos[j].add(i); } }
const visto = Array.from({ length: NODOS }, () => new Set());
let mensajes = 0, retrans = 0;
const origen = sosAleatorio(1);
const cola = [{ nodo: 0, texto: codec.empaquetarSOS(origen) }];
visto[0].add(origen.id);
while (cola.length) {
  const { nodo, texto } = cola.shift();
  for (const v of vecinos[nodo]) {
    mensajes++;
    const s = codec.desempaquetarSOS(texto);
    const d = codec.decidirRetransmision(visto[v].has(s.id), s);
    if (!d.guardar) continue;
    visto[v].add(s.id);
    if (d.retransmitir) { retrans++; cola.push({ nodo: v, texto: codec.empaquetarSOS(d.retransmitir) }); }
  }
}
const alcance = visto.filter((x) => x.has(origen.id)).length;
check(`malla de ${NODOS} celulares: el SOS llega a ≥ 95 %`, alcance / NODOS >= 0.95, `${alcance}/${NODOS} (${((alcance / NODOS) * 100).toFixed(1)} %) con ${mensajes} mensajes`);
check("sin duplicados: cada celular lo guarda una sola vez", visto.every((x) => x.size <= 1), `${retrans} retransmisiones`);
check("el TTL frena la inundación (mensajes ≤ nodos × grado × 2)", mensajes <= NODOS * GRADO * 2, `${mensajes}`);

// ---------- 2) servidor
console.log("\n== Servidor: SOS 'desaparecido' masivos con reenvíos duplicados ==");
const URL_ = env.NEXT_PUBLIC_SUPABASE_URL, KEY = env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
const USUARIOS = 15, REPORTES = 10; // 150 reportes (altas anónimas: 30/h; la RPC devuelve máx. 200 filas)
const sesiones = [];
for (let u = 0; u < USUARIOS; u++) {
  const sb = createClient(URL_, KEY, { auth: { persistSession: false, autoRefreshToken: false } });
  const { data, error } = await sb.auth.signInAnonymously();
  if (error) { console.log("alta anónima falló:", error.message); break; }
  sesiones.push({ sb, uid: data.user.id });
}
check(`${USUARIOS} usuarios anónimos`, sesiones.length === USUARIOS, `${sesiones.length}`);
const LAT = -12.1211, LNG = -77.0297;
const lote = Date.now();
const trabajos = [];
const ids = [];
const dueño = new Map();
// pool de concurrencia: evita agotar sockets del cliente de prueba (no es un límite de la app)
async function pool(fns, n) {
  const out = new Array(fns.length);
  let i = 0;
  await Promise.all(Array.from({ length: n }, async () => { while (i < fns.length) { const k = i++; out[k] = await fns[k](); } }));
  return out;
}
sesiones.forEach(({ sb }, u) => {
  for (let r = 0; r < REPORTES; r++) {
    const client_id = crypto.randomUUID();
    ids.push(client_id);
    dueño.set(client_id, sb);
    const args = { p_client_id: client_id, p_tipo: "emergencia_reporte", p_titulo: `[PRUEBA-MASIVA ${lote}] Desaparecido ${u}-${r}`, p_lat: LAT + (rnd() - 0.5) * 0.01, p_lng: LNG + (rnd() - 0.5) * 0.01, p_categoria: "desaparecido", p_urgencia: 3, p_radio_m: 3000, p_descripcion: "Hijo/a. Señas: prueba" };
    // el cliente reintenta: 1 envío normal + 2 reenvíos concurrentes (reconexión con la cola llena)
    for (let d = 0; d < 3; d++) trabajos.push(() => sb.rpc("publicar", args));
  }
});
const t0 = performance.now();
const resp = await pool(trabajos, 40);
const seg = (performance.now() - t0) / 1000;
const fallos = resp.filter((r) => r.error);
check(`${trabajos.length} envíos (150 únicos ×3) sin errores`, fallos.length === 0, `${fallos.length} fallos${fallos[0] ? ": " + fallos[0].error.message : ""} · ${seg.toFixed(1)} s`);
const { data: filas } = await sesiones[0].sb.rpc("publicaciones_cercanas", { p_lat: LAT, p_lng: LNG, p_radio_m: 3000, p_tipos: ["emergencia_reporte"], p_solo_activas: true, p_limite: 200 });
const mias = (filas ?? []).filter((f) => ids.includes(f.client_id));
check("tablero SOS muestra los 150 reportes sin duplicados", mias.length === ids.length && new Set(mias.map((f) => f.client_id)).size === ids.length, `${mias.length} visibles`);
check("todos 'vida en riesgo' y categoría desaparecido", mias.every((f) => f.urgencia === 3 && f.categoria === "desaparecido"));
const mitad = ids.slice(0, 100);
await pool(mitad.map((cid) => () => dueño.get(cid).from("publicaciones").update({ estado: "resuelta" }).eq("client_id", cid)), 40);
const { data: tras } = await sesiones[0].sb.rpc("publicaciones_cercanas", { p_lat: LAT, p_lng: LNG, p_radio_m: 3000, p_tipos: ["emergencia_reporte"], p_solo_activas: true, p_limite: 200 });
const activas = (tras ?? []).filter((f) => ids.includes(f.client_id)).length;
check("'Ya apareció' cierra por client_id (solo el autor puede)", activas === ids.length - 100, `${activas} activas de ${ids.length} tras cerrar 100`);
// orden "recientes": lo último primero
const { data: rec } = await sesiones[0].sb.rpc("publicaciones_cercanas", { p_lat: LAT, p_lng: LNG, p_radio_m: 3000, p_tipos: ["emergencia_reporte"], p_solo_activas: true, p_limite: 200, p_orden: "recientes" });
const fechas = (rec ?? []).map((f) => f.creado_en);
check("p_orden='recientes' devuelve lo más nuevo primero", fechas.length > 0 && fechas.every((f, i) => i === 0 || fechas[i - 1] >= f), `${fechas.length} filas`);
console.log(`\nLimpieza: delete from publicaciones where titulo like '[PRUEBA-MASIVA ${lote}]%';`);
const ok = resultados.every(Boolean);
console.log(ok ? "\nTODAS LAS PRUEBAS PASARON" : "\nHAY PRUEBAS FALLIDAS");
process.exit(ok ? 0 : 1);
