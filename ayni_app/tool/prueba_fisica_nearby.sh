#!/usr/bin/env bash
# Kit de la prueba física Nearby v1 (2 Android, sin Internet).
# Ver docs/ayni-2.0/prueba-fisica-nearby.md (casos F1–F10).
#
#   tool/prueba_fisica_nearby.sh dispositivos           # lista los físicos
#   tool/prueba_fisica_nearby.sh instalar [env.json]    # build + install -r
#   tool/prueba_fisica_nearby.sh logs                   # logcat de ambos
#   tool/prueba_fisica_nearby.sh cifrado                # F10 en ambos
#   tool/prueba_fisica_nearby.sh bateria inicio|fin     # F9
#
# No desinstala ni borra datos: `install -r` conserva la base cifrada.
# Los emuladores se excluyen a propósito (no tienen radio Nearby real).
set -euo pipefail
cd "$(dirname "$0")/.."
PKG=pe.ayni.app
SALIDA="${SALIDA:-build/prueba_fisica}"
mkdir -p "$SALIDA"

fisicos() {
  adb devices | awk 'NR>1 && $2=="device" && $1 !~ /^emulator-/ {print $1}'
}

exigir_dos() {
  mapfile -t DEVS < <(fisicos)
  if [ "${#DEVS[@]}" -lt 2 ]; then
    echo "Se necesitan 2 Android físicos; hay ${#DEVS[@]}: ${DEVS[*]:-ninguno}" >&2
    exit 2
  fi
}

ficha() {
  local s=$1
  printf '%s | %s %s | Android %s (API %s) | abi %s\n' "$s" \
    "$(adb -s "$s" shell getprop ro.product.manufacturer | tr -d '\r')" \
    "$(adb -s "$s" shell getprop ro.product.model | tr -d '\r')" \
    "$(adb -s "$s" shell getprop ro.build.version.release | tr -d '\r')" \
    "$(adb -s "$s" shell getprop ro.build.version.sdk | tr -d '\r')" \
    "$(adb -s "$s" shell getprop ro.product.cpu.abi | tr -d '\r')"
}

case "${1:-}" in
  dispositivos)
    for s in $(fisicos); do ficha "$s"; done
    ;;
  instalar)
    exigir_dos
    ENV="${2:-env/network.json}"
    # arm64 + armeabi-v7a: el APK debug por defecto no siempre trae ambas.
    flutter build apk --debug --target-platform android-arm64,android-arm \
      --dart-define-from-file="$ENV"
    for s in "${DEVS[@]}"; do
      ficha "$s" | tee -a "$SALIDA/dispositivos.txt"
      adb -s "$s" install -r build/app/outputs/flutter-apk/app-debug.apk
    done
    ;;
  logs)
    exigir_dos
    for s in "${DEVS[@]}"; do
      adb -s "$s" logcat -c
      adb -s "$s" logcat -v time flutter:V NearbyConnections:V \
        NearbyMediums:V NearbyMessages:V AndroidRuntime:E '*:S' \
        >"$SALIDA/logcat_$s.txt" &
      echo "logcat de $s → $SALIDA/logcat_$s.txt (pid $!)"
    done
    echo "Ctrl+C para terminar."
    wait
    ;;
  cifrado)
    exigir_dos
    for s in "${DEVS[@]}"; do
      cab=$(adb -s "$s" exec-out run-as "$PKG" head -c 16 files/ayni.db | xxd -p)
      plano=$(printf 'SQLite format 3\0' | xxd -p)
      if [ "$cab" = "$plano" ]; then r="NO CIFRADA"; else r="cifrada"; fi
      echo "$s files/ayni.db cabecera=$cab → $r" | tee -a "$SALIDA/F10.txt"
    done
    ;;
  bateria)
    exigir_dos
    fase="${2:?inicio|fin}"
    for s in "${DEVS[@]}"; do
      if [ "$fase" = inicio ]; then
        adb -s "$s" shell dumpsys batterystats --reset >/dev/null
      fi
      echo "$(date +%T) $s $fase nivel=$(adb -s "$s" shell dumpsys battery | awk '/level/{print $2}')" \
        | tee -a "$SALIDA/F9.txt"
      if [ "$fase" = fin ]; then
        adb -s "$s" shell dumpsys batterystats "$PKG" >"$SALIDA/batterystats_$s.txt"
      fi
    done
    ;;
  *)
    sed -n '2,12p' "$0"
    exit 1
    ;;
esac
