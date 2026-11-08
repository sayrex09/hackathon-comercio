#!/usr/bin/env bash
# Genera test/busqueda/equivalencia_happyface.json ejecutando con Node el
# código ORIGINAL de happyface (rama origin/happyface, src/lib/familia.ts):
# - la función `tituloDesaparecido` tal cual;
# - la expresión `descripcion:` de `reportarDesaparecido` tal cual.
# No se copia nada a la app: el JSON solo guarda entradas y salidas, y la
# prueba de Dart comprueba que el port da lo mismo.
# Uso: tool/equivalencia_happyface.sh   (requiere node >= 22 y git)
set -euo pipefail
cd "$(dirname "$0")/.."
REF="${HAPPYFACE_REF:-origin/happyface}"
SRC="$(git show "$REF:src/lib/familia.ts")"
TMP="${TMPDIR:-/tmp}/equiv_happyface.$$.mjs"
trap 'rm -f "$TMP"' EXIT

# Función completa (de `export function tituloDesaparecido` hasta su `}`),
# sin los tipos de TypeScript.
TITULO="$(printf '%s\n' "$SRC" | awk '/^export function tituloDesaparecido/{p=1} p{print} p&&/^}/{exit}' \
  | sed -e 's/^export //' -e 's/(f: Pick<Familiar, "nombre" | "edad">): string/(f)/')"
# Expresión de la descripción, tal cual aparece en reportarDesaparecido.
DESC="$(printf '%s\n' "$SRC" | grep -m1 -E '^\s+descripcion: \[' | sed -E 's/^\s+descripcion: //; s/,\s*$//')"
[ -n "$TITULO" ] && [ -n "$DESC" ] || { echo "No se encontró el código en $REF" >&2; exit 1; }

cat > "$TMP" <<EOF
$TITULO
const descripcion = (f) => $DESC;
const casos = [
  { nombre: "Rosa", edad: 72, senas: "" },
  { nombre: "Rosa Quispe", edad: null, senas: "Cicatriz en la mano izquierda" },
  { nombre: "Juan", edad: 0, senas: "Lunar en la frente" },
  { nombre: "María José de los Ángeles Huamán Mamani Fernández Villanueva", edad: 81, senas: "Usa bastón" },
  { nombre: "Ñuño Ccori", edad: 35, senas: "Tatuaje de cóndor" },
];
const salida = casos.map((c) => ({
  entrada: c,
  titulo: tituloDesaparecido(c),
  descripcion: descripcion({ ...c, parentesco: null }),
}));
process.stdout.write(JSON.stringify({ fuente: "$REF:src/lib/familia.ts", casos: salida }, null, 2) + "\n");
EOF
mkdir -p test/busqueda
node "$TMP" > test/busqueda/equivalencia_happyface.json
echo "OK → test/busqueda/equivalencia_happyface.json ($(git rev-parse --short "$REF"))"
