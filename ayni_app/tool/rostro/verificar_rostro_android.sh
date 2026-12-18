#!/usr/bin/env bash
# Motor de rostro real (ML Kit + LiteRT) en un emulador o celular.
#   tool/rostro/verificar_rostro_android.sh <carpeta_con_fotos> [serial]
# Las fotos (<persona>_<n>.jpg, retratos con una sola cara) se copian a la
# caché de la app y se borran al terminar; no van en el repositorio.
# Deja las líneas RESULTADO en build/rostro_dispositivo.log para
# tool/rostro/comparar_dispositivo.py.
set -euo pipefail
cd "$(dirname "$0")/../.."
FOTOS="${1:?carpeta con fotos <persona>_<n>.jpg}"
SERIAL="${2:-emulator-5554}"
A=(adb -s "$SERIAL")
PKG=pe.ayni.app
LOG=build/rostro_dispositivo.log

flutter build apk --debug -t integration_test/rostro_dispositivo_test.dart >/dev/null
"${A[@]}" uninstall "$PKG" >/dev/null 2>&1 || true
"${A[@]}" install build/app/outputs/flutter-apk/app-debug.apk >/dev/null

"${A[@]}" shell run-as "$PKG" mkdir -p cache/rostro_pd
for f in "$FOTOS"/*.jpg; do
  "${A[@]}" shell "run-as $PKG sh -c 'cat > cache/rostro_pd/$(basename "$f")'" < "$f"
done

"${A[@]}" logcat -c
"${A[@]}" shell am start -W -n "$PKG/.MainActivity" >/dev/null
for _ in $(seq 1 120); do
  if "${A[@]}" logcat -d -s flutter | grep -qE 'RESULTADO FIN OK|Test failed|EXCEPTION CAUGHT|══╡'; then break; fi
  sleep 1
done
mkdir -p build
"${A[@]}" logcat -d -s flutter > "$LOG"
"${A[@]}" shell run-as "$PKG" rm -rf cache/rostro_pd
"${A[@]}" shell am force-stop "$PKG"
grep -E 'RESULTADO \{"(preparar_ms|par)|FIN OK|Expected|Actual|Test failed|EXCEPTION' "$LOG" || true
grep -q 'RESULTADO FIN OK' "$LOG"
