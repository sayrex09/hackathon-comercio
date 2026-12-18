# 07 · Auditoría de rendimiento y batería

**Regla:** nada aquí se declara «mejorado» sin medición antes/después reproducible. Hoy solo hay **líneas base parciales**.

## 7.1 Mediciones existentes

| Métrica | Valor | Cómo se midió | Estado |
|---|---|---|---|
| Tamaño APK release (fat, 3 ABIs) | 71 099 176 B (71,1 MB) | `ls -la build/app/outputs/flutter-apk/app-release.apk` | medido |
| Tamaño por ABI / AAB | — | no compilado | PENDIENTE |
| Tiempo de arranque | — | — | PENDIENTE |
| RAM / CPU en reposo | — | — | PENDIENTE |
| Renderizado (jank) | — | — | PENDIENTE |
| Batería con Nearby activo | — | — | PENDIENTE (requiere F) |
| Sync | sondeo cada 5 min en normal; backoff 5 s → 15 min (`sync_engine.dart:15-16`) | lectura | VERIFICADO (L) |
| GPS | posición reutilizada 10 min; «última posición conocida» como respaldo (`proveedor_gps.dart:92-107`) | lectura, U | VERIFICADO (U) |
| Nearby | búsqueda pausada cuando no hay SOS activo (DES-09) | lectura, U | VERIFICADO (U) |
| Mapas | `flutter_map` con teselas OSM; sin caché en disco propio | lectura | VERIFICADO PARCIALMENTE |
| Imágenes | fotos de familia locales (sin descarga); publicaciones sin fotos | lectura | n/a |

## 7.2 Riesgos de rendimiento detectados por lectura

| ID | Prioridad | Riesgo | Dónde |
|---|---|---|---|
| PERF-01 | P1 | APK de 71 MB en un barrio con datos limitados: fat APK con `arm64-v8a`, `armeabi-v7a`, `x86_64` | `flutter build apk` sin `--split-per-abi`; sin AAB |
| PERF-02 | P2 | Mapa: cada apertura descarga teselas; sin internet el mapa queda gris aunque haya caché HTTP del sistema | `mapa_screen.dart` |
| PERF-03 | P2 | Listas de publicaciones sin paginación remota (descarga las últimas N); aceptable para un barrio, no para una ciudad | `sync_engine.dart:497-522` |
| PERF-04 | P2 | Sondeo fijo cada 5 min aun con la app en segundo plano mientras el proceso viva | `sync_providers.dart` |
| PERF-05 | — | Nada corre en segundo plano (sin servicio): batería protegida, pero Nearby y sync se detienen al cerrar la app (coherente con 05 §5.3) | — |

**Regla de emergencia (§11 del encargo):** cualquier ahorro de batería que se implemente **no** puede detener el envío de un SOS pendiente ni apagar Nearby mientras haya un SOS propio activo. Hoy se cumple por omisión (no hay modo ahorro).

## 7.3 Protocolo de medición (Fase D, antes de optimizar)

Ejecutar en el físico `FQPFZXKVNVAMLFK7`, APK release, 3 repeticiones, anotar mediana:

```bash
ADB=~/Android/Sdk/platform-tools/adb
# Arranque en frío (ms)
$ADB shell am force-stop pe.ayni.app
$ADB shell am start -W -n pe.ayni.app/.MainActivity | grep -E 'TotalTime|WaitTime'
# Memoria tras 30 s en Inicio
$ADB shell dumpsys meminfo pe.ayni.app | grep -E 'TOTAL PSS|TOTAL RSS'
# Jank: perfil de 60 s navegando las 4 pestañas
$ADB shell dumpsys gfxinfo pe.ayni.app framestats | head -40
# Batería (reset + 30 min con Nearby encendido y pantalla activa)
$ADB shell dumpsys batterystats --reset; sleep 1800; $ADB shell dumpsys batterystats pe.ayni.app | grep -iE 'Estimated power|Wifi|Bluetooth'
# Tamaños
flutter build apk --release --split-per-abi --dart-define-from-file=env/remoto.json && ls -la build/app/outputs/flutter-apk/
flutter build appbundle --release --dart-define-from-file=env/remoto.json && ls -la build/app/outputs/bundle/release/
```

Resultados → tabla 7.1 con fecha y SHA.

## 7.4 Acciones

| ID | Prioridad | Acción | Medición de éxito |
|---|---|---|---|
| PERF-A | P1 | Línea base completa (7.3) | tabla 7.1 sin «PENDIENTE» |
| PERF-B | P1 | `--split-per-abi` para APK de pruebas; AAB para tienda | arm64 APK esperado ≈ 25–30 MB (a confirmar midiendo) |
| PERF-C | P2 | Caché de teselas en disco acotada (≈ 50 MB) solo para la zona del usuario | mapa visible sin internet en zona vista antes |
| PERF-D | P2 | Pausar sondeo cuando `AppLifecycleState.paused` > 2 min; reanudar al volver | menos despertares; sin pérdida de pendientes (prueba U) |
