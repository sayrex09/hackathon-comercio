// Carga un módulo .ts sin dependencias propias (transpilado al vuelo con `typescript`), para probar/ejecutar el código REAL de la app desde Node.
import { readFileSync } from "node:fs";
import ts from "typescript";

export async function cargarTS(ruta, base = import.meta.url) {
  const fuente = readFileSync(new URL(ruta, base), "utf8");
  const js = ts.transpileModule(fuente, { compilerOptions: { module: ts.ModuleKind.ESNext, target: ts.ScriptTarget.ES2022 } }).outputText;
  return import("data:text/javascript;base64," + Buffer.from(js).toString("base64"));
}
