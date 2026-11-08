// Comprueba que el port Java del detector (el que corre en el servicio Android en segundo plano) se comporta
// IGUAL que la versión TypeScript, muestra por muestra, sobre las mismas señales. Uso: node scripts/prueba-detector-java.mjs
// Requiere un JDK (JAVA_HOME o `javac` en el PATH).
import { execFileSync } from "node:child_process";
import { mkdtempSync, writeFileSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { cargarTS } from "./_ts.mjs";

const { DetectorSismo } = await cargarTS("../src/lib/detector-sismo.ts");
const javac = process.env.JAVA_HOME ? join(process.env.JAVA_HOME, "bin/javac") : "javac";
const java = process.env.JAVA_HOME ? join(process.env.JAVA_HOME, "bin/java") : "java";

let semilla = 99;
const rnd = () => ((semilla = (semilla * 1664525 + 1013904223) % 4294967296) / 4294967296);
const gauss = () => Math.sqrt(-2 * Math.log(rnd() + 1e-12)) * Math.cos(2 * Math.PI * rnd());
const G = 9.81, HZ = 50;
const sismo = (ini, dur, amp, f1 = 2, f2 = 5) => (t) => {
  if (t < ini || t > ini + dur) return null;
  const k = Math.min(1, (t - ini) / 2) * Math.min(1, (ini + dur - t) / 2);
  return [amp * k * (Math.sin(2 * Math.PI * f1 * t) + 0.5 * Math.sin(2 * Math.PI * f2 * t + 1)), amp * 0.7 * k * Math.sin(2 * Math.PI * f1 * t + 2), amp * 0.5 * k * Math.sin(2 * Math.PI * f2 * t)];
};
const buzz = (t) => (t >= 30 && t < 50 && Math.floor(t - 30) % 2 === 0 ? [2.5 * Math.sin(2 * Math.PI * 17 * t), 0, 1.5 * Math.sin(2 * Math.PI * 23 * t)] : null);
const escenarios = [
  ["sismo 1 m/s²", 60, sismo(30, 15, 1)],
  ["sismo 0,5 m/s²", 60, sismo(30, 15, 0.5)],
  ["sismo 4 m/s² frecuencias altas", 60, sismo(30, 15, 4, 8, 12)],
  ["sismo débil 0,08", 60, sismo(30, 15, 0.08)],
  ["sismo + segunda sacudida a los 90 s (enfriamiento)", 240, (t) => sismo(30, 15, 1)(t) ?? sismo(120, 15, 1)(t)],
  ["golpe único", 60, (t) => (t > 30 && t < 30.3 ? [Math.exp(-(t - 30) * 15) * 6 * Math.sin((t - 30) * 90), 0, 0] : null)],
  ["vibración 1 s sí / 1 s no", 90, buzz],
  ["caminando", 120, (t) => [0.5 * Math.sin(2 * Math.PI * 0.9 * t), 0.7 * Math.sin(2 * Math.PI * 1.8 * t), 3 * Math.sin(2 * Math.PI * 1.8 * t)]],
  ["levantar el celular", 90, (t) => { if (t < 30) return null; const a = Math.min(1, (t - 30) / 2) * 1.2; return [1.5 * Math.sin(2 * Math.PI * 1.7 * t), 1.2 * Math.sin(2 * Math.PI * 1.9 * t), Math.sin(2 * Math.PI * 1.7 * t), G * Math.sin(a), 0, G * Math.cos(a)]; }],
  ["deslizar por la mesa", 90, (t) => (t > 30 && t < 36 ? [1.2, 0, 0] : null)],
  ["vehículo", 200, (t) => [0.3 * gauss(), 0.3 * gauss(), 0.3 * gauss() + (Math.floor(t) % 17 === 0 ? 4 * Math.sin(40 * t) : 0)]],
  ["sismo tras tocar la pantalla (perturbar a los 28 s)", 60, sismo(30, 15, 1), 28],
  ["reposo 5 min", 300, () => null],
];
for (let k = 0; k < 25; k++) {
  const amp = 0.6 + rnd() * 3, ini = 40 + rnd() * 20;
  escenarios.push([`aleatorio ${k}`, ini + 40, sismo(ini, 12 + rnd() * 8, amp, 0.8 + rnd() * 8, 2 + rnd() * 10)]);
}

const lineas = [];
const esperado = [];
for (const [nombre, dur, f, perturbarEn] of escenarios) {
  const d = new DetectorSismo();
  lineas.push("N");
  esperado.push(`N`);
  let perturbado = false;
  for (let i = 0; i < dur * HZ; i++) {
    const t = i / HZ;
    const tms = 1000 + t * 1000 + (rnd() - 0.5) * 6;
    if (perturbarEn !== undefined && !perturbado && t >= perturbarEn) { perturbado = true; lineas.push(`P,${tms.toFixed(3)}`); d.perturbar(tms); }
    const s = f(t) ?? [0, 0, 0];
    const gr = s[3] !== undefined ? [s[3], s[4], s[5]] : [0, 0, G];
    // se redondea a 4 decimales: es exactamente lo que lee Java del CSV
    const x = +(gr[0] + s[0] + gauss() * 0.03).toFixed(4), y = +(gr[1] + s[1] + gauss() * 0.03).toFixed(4), z = +(gr[2] + s[2] + gauss() * 0.03).toFixed(4);
    const T = +tms.toFixed(3);
    lineas.push(`S,${T},${x},${y},${z}`);
    const e = d.push({ t: T, x, y, z });
    if (e) { d.enfriar(T); esperado.push(`E,${e.t.toFixed(3)},${e.rms.toFixed(4)},${e.pico.toFixed(4)},${e.duracion.toFixed(2)}`); }
  }
}
const dir = mkdtempSync(join(tmpdir(), "ayni-det-"));
try {
  writeFileSync(join(dir, "muestras.csv"), lineas.join("\n"));
  const fuente = new URL("../android/app/src/main/java/pe/ayni/vecinal/DetectorSacudidas.java", import.meta.url).pathname;
  const cli = new URL("./java/EquivalenciaDetector.java", import.meta.url).pathname;
  execFileSync(javac, ["-encoding", "UTF-8", "-d", join(dir, "out"), fuente, cli], { stdio: "inherit" });
  const salida = execFileSync(java, ["-cp", join(dir, "out"), "pe.ayni.vecinal.EquivalenciaDetector", join(dir, "muestras.csv")], { encoding: "utf8", maxBuffer: 1 << 26 }).trim().split("\n");
  const exp = esperado;
  let diferencias = 0;
  if (salida.length !== exp.length) diferencias++;
  for (let i = 0; i < Math.min(salida.length, exp.length); i++) if (salida[i] !== exp[i]) { diferencias++; if (diferencias < 6) console.log("DIF", i, "ts:", exp[i], "java:", salida[i]); }
  const eventos = exp.filter((l) => l.startsWith("E")).length;
  console.log(`${diferencias === 0 ? "✅" : "❌"} Java == TypeScript en ${escenarios.length} escenarios (${lineas.length} muestras): ${eventos} eventos, ${diferencias} diferencias`);
  process.exit(diferencias === 0 && eventos > 20 ? 0 : 1);
} finally {
  rmSync(dir, { recursive: true, force: true });
}
