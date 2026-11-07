#!/usr/bin/env bash
# Persistencia real en Android (Keystore + SQLite3MultipleCiphers) a través
# de un reinicio del proceso. No usa red. Requiere un emulador/dispositivo.
#   tool/verificar_persistencia_android.sh [serial]
set -euo pipefail
cd "$(dirname "$0")/.."
SERIAL="${1:-emulator-5554}"
A=(adb -s "$SERIAL")
PKG=pe.ayni.app
flutter build apk --debug -t integration_test/persistencia_dispositivo_test.dart >/dev/null
"${A[@]}" uninstall "$PKG" >/dev/null 2>&1 || true
"${A[@]}" install build/app/outputs/flutter-apk/app-debug.apk >/dev/null

lanzar() {
  "${A[@]}" logcat -c
  "${A[@]}" shell am start -W -n "$PKG/.MainActivity" >/dev/null
  for _ in $(seq 1 60); do
    if "${A[@]}" logcat -d -s flutter | grep -qE 'RESULTADO (escribir|verificar) OK|Test failed|EXCEPTION CAUGHT|══╡'; then break; fi
    sleep 1
  done
  "${A[@]}" logcat -d -s flutter | grep -E 'RESULTADO|Expected|Actual|Test failed|EXCEPTION' || true
}

echo "== arranque 1"; lanzar
"${A[@]}" shell am force-stop "$PKG"
sleep 1
"${A[@]}" shell pidof "$PKG" && { echo "el proceso sigue vivo" >&2; exit 1; } || echo "== proceso detenido"
echo "== arranque 2"; lanzar
"${A[@]}" shell am force-stop "$PKG"
