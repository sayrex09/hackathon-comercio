#!/usr/bin/env bash
# Ejecuta o compila Ayni 2.0 contra Supabase usando env/local.json.
#
#   tool/dev_local.sh run          # flutter run (dispositivo/emulador conectado)
#   tool/dev_local.sh apk          # flutter build apk --debug
#   tool/dev_local.sh test         # pruebas de integración contra Supabase local
#
# Antes de lanzar comprueba, sin imprimir la clave:
#   - que env/local.json existe, está ignorado por git y no está versionado;
#   - que trae SUPABASE_URL y SUPABASE_ANON_KEY;
#   - que la clave NO es secreta (sb_secret_ / JWT service_role).
# Si la URL es local (127.0.0.1:54321) y hay un dispositivo por adb, crea
# `adb reverse` para que el teléfono/emulador alcance el Supabase del PC.
set -euo pipefail
cd "$(dirname "$0")/.."

ENV_FILE="env/local.json"
MODO="${1:-run}"; shift || true

[[ -f "$ENV_FILE" ]] || { echo "Falta $ENV_FILE (copia env/example.json y rellénalo)." >&2; exit 1; }
git check-ignore -q "$ENV_FILE" || { echo "$ENV_FILE NO está en .gitignore: abortando." >&2; exit 1; }
if git ls-files --error-unmatch "$ENV_FILE" >/dev/null 2>&1; then
  echo "$ENV_FILE está versionado en git: sácalo del índice antes de seguir." >&2; exit 1
fi

URL=$(python3 - "$ENV_FILE" <<'PY'
import base64, json, sys
d = json.load(open(sys.argv[1]))
url, key = d.get("SUPABASE_URL", ""), d.get("SUPABASE_ANON_KEY", "")
if not url or not key:
    sys.exit("Faltan SUPABASE_URL y/o SUPABASE_ANON_KEY en env/local.json")
if key.startswith("sb_secret_"):
    sys.exit("env/local.json contiene una clave SECRETA; usa la publishable/anon")
parts = key.split(".")
if len(parts) == 3:
    pad = parts[1] + "=" * (-len(parts[1]) % 4)
    if json.loads(base64.urlsafe_b64decode(pad)).get("role") != "anon":
        sys.exit("La clave JWT de env/local.json no tiene rol anon")
print(url)
PY
)

if [[ "$URL" =~ ^http://(127\.0\.0\.1|localhost):([0-9]+) ]] && command -v adb >/dev/null; then
  PUERTO="${BASH_REMATCH[2]}"
  if adb get-state >/dev/null 2>&1; then
    adb reverse "tcp:$PUERTO" "tcp:$PUERTO" >/dev/null && echo "adb reverse tcp:$PUERTO activo"
  fi
fi

DEF="--dart-define-from-file=$ENV_FILE"
case "$MODO" in
  run)  exec flutter run "$DEF" "$@" ;;
  apk)  exec flutter build apk --debug "$DEF" "$@" ;;
  test) exec flutter test -j 1 --tags supabase-local "$DEF" test/integration/ "$@" ;;
  *)    echo "Uso: $0 {run|apk|test} [args de flutter]" >&2; exit 2 ;;
esac
