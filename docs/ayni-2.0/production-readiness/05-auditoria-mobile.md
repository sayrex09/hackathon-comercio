# 05 · Auditoría móvil (Android, Nearby, permisos, release)

## 5.1 Configuración Android

| Punto | Valor | Estado |
|---|---|---|
| `applicationId` | `pe.ayni.app` (estable desde el scaffold `2ab8a88`) | VERIFICADO — **no cambiar** |
| Versión | `1.0.0+1` (`pubspec.yaml:19`) → `versionCode 1` | PENDIENTE: política de versionado (ver 10) |
| SDKs | `compileSdk/minSdk/targetSdk` = valores de Flutter 3.47 (`flutter.*`) | VERIFICADO; fijar explícitamente `minSdk` cuando se decida el parque de teléfonos (hoy 24 por defecto de Flutter — comprobar en 05.4) |
| AGP / Kotlin | AGP 9, Kotlin built-in; `flutter_tts` vendorizado por eso (`third_party/flutter_tts/VENDORED.md`) | VERIFICADO; riesgo de mantenimiento P2 (volver a pub.dev cuando publiquen sin KGP) |
| `allowBackup` | `false` | VERIFICADO |
| Componentes exportados | solo `MainActivity` | VERIFICADO |
| Deep links | ninguno | VERIFICADO (no hay superficie) |
| Red en claro | no permitida en release (`Env.validar`) | VERIFICADO (U) |
| Firma | keystore `~/.config/ayni/release/ayni-release.jks`, APK actual firmado `CN=Ayni` | VERIFICADO (E) |
| Tamaño APK release | 71 099 176 B (71,1 MB, fat APK con 3 ABIs) | medido; AAB/`--split-per-abi` pendiente (ver 07) |

## 5.2 Permisos: justificación y mínimo

| Permiso | Para qué | ¿Necesario? |
|---|---|---|
| INTERNET | Supabase | sí |
| ACCESS_FINE/COARSE_LOCATION | SOS y publicaciones con punto; Nearby exige ubicación en API < 31 | sí; **solo en primer plano** (sin BACKGROUND_LOCATION) ✔ |
| BLUETOOTH, BLUETOOTH_ADMIN | Nearby en API ≤ 30 | sí (con `maxSdkVersion="30"` — comprobar en Manifest, si falta es P2) |
| BLUETOOTH_ADVERTISE/CONNECT/SCAN | Nearby API ≥ 31 | sí; SCAN debería llevar `neverForLocation` si no se usa para ubicar (P2) |
| ACCESS/CHANGE_WIFI_STATE, NEARBY_WIFI_DEVICES | Nearby Wi-Fi directo | sí |
| CAMERA / fotos | **no declarado**; `image_picker` usa intents del sistema (la foto de «Mi familia» se elige con la app de cámara/galería) | correcto, mínimo |

Todos los permisos se piden en contexto (`permission_handler`) y Nearby es opt-in explícito (`activacion_nearby.dart:50-72`, guarda `nearbyConsentido`).

## 5.3 Nearby y protocolo AYNI1 (§8)

| Punto | Estado | Evidencia |
|---|---|---|
| Transporte | `nearby_connections` 4.3.0 (Google Play Services Nearby, BSD-2); estrategia `P2P_CLUSTER` | L |
| Cifrado de canal | lo da GMS Nearby (cifrado punto a punto tras aceptar conexión); la app además muestra un **código** para comparar entre personas (`nearby_communication_service.dart:39-65,383-397`) | L, U |
| Autenticidad de mensajes | **sin firma propia**: cualquier teléfono aceptado puede inyectar un SOS. Ed25519 queda como requisito previo de mesh (`mesh_relay_engine.dart:88-91`) | PENDIENTE P2 (aceptable para alcance directo con código comparado; **no** para mesh) |
| Confirmaciones | ACK por mensaje; `EstadoEntrega.confirmado` solo con ACK (`almacen_nearby.dart:151,276`) | U |
| Duplicados | por `client_id` en `AlmacenNearby` (SQLite cifrado) | U |
| Segundo plano | no hay servicio en primer plano ni WorkManager: Nearby **solo funciona con la app abierta** | L — debe decirse en la UI («mantén la app abierta»), hoy no se dice (P1) |
| Batería | pausa de búsqueda, GPS reutilizado 10 min, sync 1/5 min (DES-09) | U, sin medición |
| AYNI1 (código compacto) | genera y decodifica (`sos_compacto.dart`); no hay pantalla para introducirlo (`codigo_screen.dart:17`) | U; P1 funcional, no bloqueante |
| **Prueba física** | **NINGUNA**. El emulador no tiene Bluetooth/Wi-Fi Direct. Hace falta un segundo Android físico. | BLOQUEADO (hardware) |
| Mesh multisalto | `MeshRelayDeshabilitado` es la única implementación; no hay flag que la active | VERIFICADO: deshabilitada |
| Sonar / biometría | 0 coincidencias en `lib/` | VERIFICADO: no existen |

**Conclusión honesta:** Nearby directo está implementado y probado con transporte falso (U). No se puede afirmar que funcione entre dos teléfonos hasta la prueba física. Mesh, Sonar y biometría no son capacidades de esta app y no deben mencionarse como tales en tienda ni en la política.

## 5.4 Validación en dispositivo (Fase D) — plan

Dispositivos disponibles: emulador `Pixel_10_Pro_XL` (API 36) y físico `FQPFZXKVNVAMLFK7` (modelo y API a registrar con `adb shell getprop ro.product.model ro.build.version.sdk`).

| Prueba | Emulador | Físico 1 | Físico 2 (falta) |
|---|---|---|---|
| Arranque, onboarding, 4 pestañas | pendiente E | pendiente F | — |
| Texto 200 % + 320 dp | U (28) | pendiente F (ajustes del sistema) | — |
| TalkBack recorrido SOS | — (emulador sin TalkBack fiable) | pendiente F | — |
| Matriz offline 04 §4.4 | parcial | pendiente F | — |
| Permisos denegados (ubicación, Nearby) | pendiente E | pendiente F | — |
| Internet lento / pérdida | `adb shell svc wifi disable` | modo avión | — |
| Reinicio | `adb reboot` | `adb reboot` | — |
| Nearby directo | imposible | — | **BLOQUEADO** |
| Batería baja / memoria limitada | `adb shell am send-trim-memory` | `dumpsys battery set level 5` | — |

Cada resultado se anota con SHA del APK (`app-release.apk.sha1`), fecha y modelo.

## 5.5 Acciones

| ID | Prioridad | Acción | Prueba |
|---|---|---|---|
| MOB-01 | **P0** | Ejecutar 5.4 en el físico con el APK actual `5f4f2df` (nivel F) | tabla rellena |
| MOB-02 | P1 | Texto en pantalla Nearby: «funciona solo con la app abierta y la pantalla encendida» | widget |
| MOB-03 | P1 | Confirmar/añadir `maxSdkVersion="30"` en BLUETOOTH/ADMIN y `neverForLocation` en SCAN | manifest merge (`build/.../merged_manifest`) |
| MOB-04 | P2 | Fijar `minSdk` explícito tras decidir el parque | build |
| MOB-05 | P2 | Volver a `flutter_tts` de pub.dev cuando haya versión sin KGP | build + `tts_test` |
| MOB-06 | P2 | Firma Ed25519 de mensajes Nearby (antes de cualquier mesh) | unit |
