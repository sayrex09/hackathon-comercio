// Pruebas del detector de sacudidas con señales SINTÉTICAS (no hay sismos reales para calibrar).
// Uso: node scripts/prueba-detector.mjs
import { cargarTS } from "./_ts.mjs";
const { DetectorSismo } = await cargarTS("../src/lib/detector-sismo.ts");

let semilla = 7;
const rnd = () => ((semilla = (semilla * 1664525 + 1013904223) % 4294967296) / 4294967296);
const gauss = () => Math.sqrt(-2 * Math.log(rnd() + 1e-12)) * Math.cos(2 * Math.PI * rnd());
const HZ = 50, G = 9.81;
const res = [];
const check = (n, ok, d = "") => { res.push(ok); console.log(`${ok ? "✅" : "❌"} ${n}${d ? " — " + d : ""}`); };

/** genera segundos de señal; f(t_seg) → [dx,dy,dz,(gx,gy,gz opcional)] ; devuelve eventos disparados y cuándo */
function correr(duracion, f, { ruido = 0.03, gravedad = [0, 0, G] } = {}) {
  const d = new DetectorSismo();
  const ev = [];
  const n = duracion * HZ;
  for (let i = 0; i < n; i++) {
    const t = i / HZ;
    const s = f(t) ?? [0, 0, 0];
    const g = s[3] !== undefined ? [s[3], s[4], s[5]] : gravedad;
    const e = d.push({ t: 1000 + t * 1000 + (rnd() - 0.5) * 6, x: g[0] + s[0] + gauss() * ruido, y: g[1] + s[1] + gauss() * ruido, z: g[2] + s[2] + gauss() * ruido });
    if (e) ev.push({ ...e, en: t });
  }
  return ev;
}
const sismo = (ini, dur, amp, f1 = 2, f2 = 5) => (t) => {
  if (t < ini || t > ini + dur) return null;
  const k = Math.min(1, (t - ini) / 2) * Math.min(1, (ini + dur - t) / 2); // sube y baja
  return [amp * k * (Math.sin(2 * Math.PI * f1 * t) + 0.5 * Math.sin(2 * Math.PI * f2 * t + 1)), amp * 0.7 * k * Math.sin(2 * Math.PI * f1 * t + 2), amp * 0.5 * k * Math.sin(2 * Math.PI * f2 * t)];
};

console.log("== Debe detectar ==");
for (const amp of [0.5, 1, 2, 4]) {
  const ev = correr(60, sismo(30, 15, amp));
  check(`sismo sintético amp ${amp} m/s² (2 Hz + 5 Hz, 15 s)`, ev.length === 1 && ev[0].en - 30 <= 7, ev[0] ? `detectado a +${(ev[0].en - 30).toFixed(1)} s del inicio` : "NO detectado");
}
const evH = correr(60, sismo(30, 15, 1, 8, 12));
check("sismo con frecuencias altas (8 y 12 Hz)", evH.length === 1);
const evL = correr(60, sismo(30, 20, 1, 0.8, 1.5));
check("sismo con frecuencias bajas (0,8 y 1,5 Hz)", evL.length === 1);
check("celular apoyado sobre mesa inclinada 25° (gravedad no vertical)", correr(60, sismo(30, 15, 1), { gravedad: [0, G * Math.sin(0.44), G * Math.cos(0.44)] }).length === 1);
check("ruido de sensor alto (0,05 por eje) + sismo fuerte", correr(75, sismo(45, 15, 2), { ruido: 0.05 }).length === 1);

console.log("\n== NO debe detectar (falsos positivos) ==");
check("reposo total 10 min", correr(600, () => null).length === 0);
check("sacudida débil (0,08 m/s², intensidad baja) — decisión deliberada", correr(60, sismo(30, 15, 0.08)).length === 0);
check("golpe único en la mesa (impulso 0,3 s)", correr(60, (t) => (t > 30 && t < 30.3 ? [Math.exp(-(t - 30) * 15) * 6 * Math.sin((t - 30) * 90), 0, Math.exp(-(t - 30) * 15) * 4 * Math.sin((t - 30) * 70)] : null)).length === 0);
check("5 golpecitos espaciados", correr(90, (t) => { const k = Math.floor((t - 30) / 3); const u = t - 30 - k * 3; return t >= 30 && k < 5 && u < 0.25 ? [Math.exp(-u * 18) * 5 * Math.sin(u * 80), 0, 0] : null; }).length === 0);
check("zumbido corto del vibrador (0,7 s) x3", correr(90, (t) => { const k = Math.floor((t - 30) / 2); const u = t - 30 - k * 2; return t >= 30 && k < 3 && u < 0.7 ? [2.5 * Math.sin(2 * Math.PI * 17 * t), 0, 1.5 * Math.sin(2 * Math.PI * 23 * t)] : null; }).length === 0);
check("vibración de llamada 1 s sí / 1 s no (10 ciclos)", correr(90, (t) => (t >= 30 && t < 50 && Math.floor(t - 30) % 2 === 0 ? [2.5 * Math.sin(2 * Math.PI * 17 * t), 0, 1.5 * Math.sin(2 * Math.PI * 23 * t)] : null)).length === 0);
check("levantar el celular y llevarlo (se inclina y se mueve)", correr(90, (t) => { if (t < 30) return null; const u = Math.min(1, (t - 30) / 2); const a = u * 1.2; return [1.5 * Math.sin(2 * Math.PI * 1.7 * t), 1.2 * Math.sin(2 * Math.PI * 1.9 * t), 1 * Math.sin(2 * Math.PI * 1.7 * t), G * Math.sin(a), 0, G * Math.cos(a)]; }).length === 0);
check("caminando con el celular (1,8 Hz, 3 m/s²) todo el tiempo", correr(300, (t) => [0.5 * Math.sin(2 * Math.PI * 0.9 * t), 0.7 * Math.sin(2 * Math.PI * 1.8 * t), 3 * Math.sin(2 * Math.PI * 1.8 * t)]).length === 0);
check("viaje en vehículo (vibración continua 0,3 m/s² + baches)", correr(600, (t) => [0.3 * gauss(), 0.3 * gauss(), 0.3 * gauss() + (Math.floor(t) % 17 === 0 ? 4 * Math.sin(40 * t) : 0)]).length === 0);
check("celular en la mano (temblor 0,25 m/s²) y movimientos", correr(300, (t) => [0.25 * gauss() + 0.4 * Math.sin(t * 3), 0.25 * gauss(), 0.25 * gauss()]).length === 0);
check("deslizar el celular por la mesa (movimiento largo, una dirección, sin oscilar)", correr(90, (t) => (t > 30 && t < 36 ? [1.2 + 0.03 * gauss(), 0.03 * gauss(), 0.03 * gauss()] : null)).length === 0);
check("tras el gesto de tocar la pantalla (perturbar) no se arma durante 10 s", (() => {
  const d = new DetectorSismo(); const ev = [];
  for (let i = 0; i < 60 * HZ; i++) {
    const t = i / HZ;
    if (Math.abs(t - 28) < 1e-9) d.perturbar(1000 + t * 1000);
    const s = sismo(30, 15, 1)(t) ?? [0, 0, 0];
    const e = d.push({ t: 1000 + t * 1000, x: s[0] + gauss() * 0.03, y: s[1] + gauss() * 0.03, z: G + s[2] + gauss() * 0.03 });
    if (e) ev.push(e);
  }
  return ev.length === 0;
})());
check("tras una detección no vuelve a proponer durante 5 min", (() => {
  const ev = correr(240, (t) => sismo(30, 15, 1)(t) ?? sismo(120, 15, 1)(t));
  return ev.length === 1;
})());
check("muestras inválidas (NaN/undefined) no rompen ni disparan", (() => { const d = new DetectorSismo(); for (let i = 0; i < 1000; i++) if (d.push({ t: i * 20, x: NaN, y: undefined, z: Infinity })) return false; return true; })());
check("pausa de la app (salto de 30 s) no dispara", (() => { const d = new DetectorSismo(); let hits = 0; let t = 0; for (let i = 0; i < 600; i++) { t += 20; if (d.push({ t, x: 0, y: 0, z: G })) hits++; } t += 30000; for (let i = 0; i < 400; i++) { t += 20; if (d.push({ t, x: 3 * Math.sin(i), y: 0, z: G })) hits++; } return hits === 0; })());

console.log("\n== Masiva: 300 corridas × 30 min de reposo con ruido realista, 0 detecciones esperadas ==");
let falsos = 0;
const t0 = Date.now();
for (let k = 0; k < 300; k++) {
  const ruido = 0.01 + rnd() * 0.04;
  const tilt = rnd() * 1.2;
  if (correr(1800, () => null, { ruido, gravedad: [G * Math.sin(tilt), 0, G * Math.cos(tilt)] }).length) falsos++;
}
check("0 falsos positivos en 150 h simuladas de reposo", falsos === 0, `${falsos} falsos · ${((Date.now() - t0) / 1000).toFixed(1)} s`);
let perdidos = 0;
for (let k = 0; k < 200; k++) {
  const amp = 0.6 + rnd() * 3, ruido = 0.01 + rnd() * 0.04, ini = 40 + rnd() * 30;
  if (correr(ini + 40, sismo(ini, 12 + rnd() * 10, amp, 0.8 + rnd() * 8, 2 + rnd() * 10), { ruido }).length !== 1) perdidos++;
}
check("200 sismos sintéticos (amp 0,6–3,6 m/s²) → todos detectados una sola vez", perdidos === 0, `${perdidos} fallos`);

console.log(`\n${res.filter(Boolean).length}/${res.length} OK`);
process.exit(res.every(Boolean) ? 0 : 1);
