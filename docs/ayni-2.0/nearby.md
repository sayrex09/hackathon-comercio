# Nearby: SOS directo entre teléfonos (paso 7.3)

> **Estado: PROTOTIPO. La comunicación entre dos teléfonos físicos NO está
> verificada.** Lo probado es la lógica (pruebas unitarias con transportes
> falsos), el contrato con el lado Dart del plugin y que la app arranca y
> muestra la pantalla en un emulador. El emulador no sirve para P2P real.
> El plan de prueba con hardware está al final y sigue **PENDIENTE**.
>
> **Mesh multisalto: no implementado** (decisión del paso 7). Solo hay
> interfaces y una implementación que nunca retransmite.

## Qué hace

1. El autor de un SOS lo **autoriza explícitamente** para teléfonos
   cercanos. Desde «Mis SOS», el botón 📍 abre un diálogo que muestra
   exactamente qué viaja.
2. «Teléfonos cercanos» (`/cerca`) anuncia y busca a la vez
   (`P2P_CLUSTER`, servicio `pe.ayni.app.nearby.v1`).
3. Al conectar, **ambos teléfonos muestran el mismo código** (token de
   autenticación de Nearby, derivado del intercambio de claves UKEY2). Solo
   se acepta si el usuario confirma que coincide. Antes de aceptar no se
   procesa ningún byte.
4. Tras conectar, cada app se presenta (`hola`) con su id aleatorio y se
   envían los SOS autorizados que ese teléfono aún no confirmó.
5. El receptor valida el mensaje, lo guarda en SQLite cifrado y responde con
   un **ACK**: `guardado`, `duplicado`, `caducado` o `rechazado`.

### Estados que ve el usuario, por teléfono receptor

| Estado | Qué significa exactamente |
|---|---|
| **pendiente** | Autorizado; aún no hay informe de transporte de ese teléfono |
| **enviado al dispositivo** | Nearby informó que los bytes llegaron al otro teléfono |
| **confirmado por el receptor** | La app Ayni de ese teléfono lo validó y lo guardó (ACK) |
| **rechazado por el receptor** | El otro teléfono respondió que no lo guardó (caducado o inválido) |

«Confirmado» es **solo ese salto directo**. La UI lo explica y nunca dice
«entregado», «visto» ni «llegó ayuda». Si el transporte no informa a tiempo,
el estado queda en *pendiente*: no se asume el envío.

## Arquitectura (`lib/core/nearby/`)

| Archivo | Rol | Depende de |
|---|---|---|
| `protocolo_nearby.dart` | Sobre v1, validación y minimización de datos | Dart puro |
| `transporte_nearby.dart` | Puerto `TransporteNearby` y eventos | Dart puro |
| `transporte_nearby_connections.dart` | Adaptador del plugin `nearby_connections` 4.3.0 | plugin |
| `almacen_nearby.dart` | Tablas `mensajes_nearby` y `entregas_nearby` | drift (SQLCipher) |
| `nearby_communication_service.dart` | `NearbyCommunicationService`: estados, ACK, límites | puerto + almacén |
| `permisos_nearby.dart` | Permisos por versión de Android | permission_handler |
| `mesh_relay_engine.dart` | Contratos de la fase mesh (deshabilitada) | Dart puro |
| `nearby_providers.dart` | Riverpod | todos |

El servicio **no conoce la UI ni Supabase**. La UI está en
`features/emergencia/presentation/cerca_screen.dart`.

### Base de datos

El esquema pasa a **v2**. La migración `onUpgrade` crea las dos tablas e
incluye una prueba de v1 → v2 que comprueba que se conservan los datos.

- `mensajes_nearby`: salientes autorizados y entrantes validados. Se purgan
  al caducar.
- `entregas_nearby`: estado por (mensaje, teléfono receptor). Un ACK nunca se
  degrada por un informe de transporte que llegue tarde.

## Seguridad

| Requisito | Cómo se cumple |
|---|---|
| Autenticar conexiones de forma verificable | Código de Nearby/UKEY2 en ambas pantallas y aceptación manual |
| Confirmación de emparejamiento | Botones «Coincide» / «No coincide»; nada se procesa antes |
| Validar estructura y tamaño | ≤ 4096 B, claves exactas del sobre y esquema cerrado de `d` |
| Identificadores únicos y TTL | uuid v4; TTL ≤ 24 h (SOS: 6 h); se rechaza lo caducado y lo «del futuro» (> 10 min) |
| Duplicados | Mismo id → no se guarda otra vez y se responde con ACK `duplicado` |
| No transmitir bases familiares | El protocolo solo admite `hola`, `sos` y `ack`; «Mi familia» no se toca |
| Sin fotos, teléfonos ni coordenadas exactas | Zona redondeada a 2 decimales (~1 km), rechazada si trae más precisión; la nota oculta lo que parece un teléfono (7+ caracteres de dígitos, espacios o guiones que empiezan y terminan en dígito); no se reutiliza la descripción del SOS; se ignoran payloads de archivo o stream |
| Cifrado en reposo | Las tablas viven en la base SQLCipher del paso 6 |
| Cifrado en tránsito | Canal cifrado de Nearby Connections (UKEY2) |
| Evitar retransmitir lo no autorizado | v1 rechaza `s`/`ms` ≠ 0; un SOS cuyo origen ≠ teléfono conectado se rechaza; los entrantes nunca se reenvían |
| Inundación | 30 mensajes/min por conexión; tras 10 rechazos se corta; máximo 200 entrantes guardados |
| Identidad | Alias `Ayni-XXXX` derivado de un id aleatorio local; ni nombre ni uid de Supabase |

**Firmas de autor (Ed25519): no las usa v1.** En una conexión directa
autenticada, el origen es el teléfono conectado. Son requisito previo de la
fase mesh, donde un intermediario podría falsificar o revocar alertas ajenas.

## Permisos

Se declaran en `android/app/src/main/AndroidManifest.xml`; el plugin también
los aporta mediante la fusión de manifests. Se piden en tiempo de ejecución
solo al tocar «Buscar teléfonos cercanos».

| Android | Permisos en tiempo de ejecución |
|---|---|
| ≤ 11 (API ≤ 30) | `ACCESS_FINE_LOCATION` (el escaneo BLE/Wi-Fi la exige) |
| 12 (API 31–32) | `BLUETOOTH_SCAN`, `BLUETOOTH_ADVERTISE`, `BLUETOOTH_CONNECT` + ubicación |
| ≥ 13 (API 33+) | Los anteriores + `NEARBY_WIFI_DEVICES` |

También se declaran, sin diálogo: `BLUETOOTH`, `BLUETOOTH_ADMIN`,
`ACCESS_WIFI_STATE` y `CHANGE_WIFI_STATE`. **No** se usa ubicación en segundo
plano. Si el usuario bloquea un permiso, la app lo explica y abre los
Ajustes.

## Limitaciones conocidas

1. **Sin prueba entre teléfonos reales.** Descubrimiento, conexión,
   intercambio y desconexión están PENDIENTES.
2. **Solo Android.** `nearby_connections` no tiene implementación para iOS.
3. **Requiere Google Play Services** en ambos teléfonos.
4. **Solo en primer plano.** Si la app pasa a segundo plano, Android puede
   cortar el anuncio. No hay servicio en primer plano.
5. **Correlación de informes de transporte.** El plugin no devuelve el
   `payloadId` de `sendBytesPayload`. El adaptador serializa los envíos por
   teléfono y atribuye el siguiente informe saliente. Si un informe llega
   después del tiempo de espera (15 s), podría atribuirse al envío
   siguiente. Esto no afecta a *confirmado*, que depende del ACK.
6. **Callback global en el plugin.** Hay un único callback de payload, que
   cada `acceptConnection` sobrescribe. El adaptador usa el mismo para todos
   los teléfonos, así que no le afecta.
7. **Error del plugin con estados desconocidos.** Si Nearby devuelve un código
   de resultado de conexión desconocido, el lado Java envía `-1` y el plugin
   hace `Status.values[-1]` (`RangeError`). No está mitigado y debe
   vigilarse en la prueba física.
8. **Plugin poco mantenido** (última versión: febrero de 2025). Está aislado
   tras `TransporteNearby`, así que sustituirlo solo afecta al adaptador.
9. Los SOS recibidos **no están verificados por el servidor** y la UI lo
   indica. No se suben automáticamente a Supabase.

## Verificación realizada (2026-11-07)

| Qué | Cómo | Resultado |
|---|---|---|
| Protocolo, servicio, almacén, mesh y migración | `flutter test test/core/nearby/` (47 pruebas, transportes falsos) | ✅ |
| Las pruebas detectan errores reales | 3 mutaciones del servicio: aceptar retransmitidos, escuchar sin aceptar, marcar «enviado» sin informe | ✅ las 3 detectadas |
| Adaptador frente al lado Dart real del plugin | MethodChannel y EventChannel simulados (`transporte_nearby_connections_test.dart`) | ✅ |
| UI completa con transporte falso | `test/ui/nearby_ui_test.dart` | ✅ |
| Migración real v1 → v2 en SQLCipher | Emulador API 36: SOS creado con la APK debug 7.1 (esquema 1), actualización `install -r` a v2 y el SOS sigue en «Mis SOS» y se sincroniza | ✅ |
| Diálogo de autorización y pantalla | Emulador: muestra zona `-12.12, -77.03`, aviso de prototipo y estado «Pendiente» | ✅ |
| Permisos reales | Emulador: diálogos del sistema; `BLUETOOTH_SCAN/ADVERTISE/CONNECT`, `NEARBY_WIFI_DEVICES` y `ACCESS_FINE_LOCATION` concedidos | ✅ |
| El plugin arranca con Play Services | Logcat: `startDiscovery`, y `WIFI_LAN discovered service …, but that's us. Ignoring.` (se ve a sí mismo) | ✅ solo un teléfono |
| Detener | Logcat: `stopAdvertising`, `stopDiscovery`, `stopAllEndpoints`; 0 crashes | ✅ |
| APK release firmada | `apksigner`: v2, `CN=Ayni`, SHA-256 `C9:BE:…:21:4C`; permisos fusionados con `aapt2` sin conflicto | ✅ |
| **Descubrimiento, emparejamiento, intercambio y desconexión entre dos teléfonos** | — | **PENDIENTE (hardware)** |

Capturas: `p7_10` a `p7_16` (emulador, fuera del repositorio).

**Dependencia:** `permission_handler` está fijado en `^12.0.1` (12.0.3,
Android 13.0.1). Toda la línea 13.x exige `compileSdk 37`, y el proyecto usa
36, que es el máximo recomendado por AGP 9.1. La API usada es idéntica.

## Plan de prueba con hardware (PENDIENTE)

Requisitos: dos Android con Play Services, la APK release firmada instalada,
Bluetooth y Wi-Fi encendidos, y datos móviles apagados (modo B real).

| # | Paso | Resultado esperado | Estado |
|---|---|---|---|
| H1 | A y B tocan «Buscar» y conceden los permisos | Cada uno ve al otro como `Ayni-XXXX` | PENDIENTE |
| H2 | A toca «Conectar» | Ambos muestran el **mismo** código | PENDIENTE |
| H3 | Solo A acepta | A queda en «esperando»; nada se intercambia | PENDIENTE |
| H4 | B acepta | Ambos: «Conectado directamente» | PENDIENTE |
| H5 | A comparte un SOS | En A: enviado → confirmado; en B: la alerta aparece con zona aproximada | PENDIENTE |
| H6 | A vuelve a compartir el mismo SOS | B no lo duplica | PENDIENTE |
| H7 | B pulsa «Desconectar» | Ambos quitan el par | PENDIENTE |
| H8 | Se autoriza un SOS sin B cerca; luego B se acerca | Queda pendiente y se envía al conectar | PENDIENTE |
| H9 | Se rechaza el código en un teléfono | No conecta | PENDIENTE |
| H10 | Se busca a ~10 m y ~30 m, con y sin paredes | Registrar el alcance real | PENDIENTE |

Hay que registrar el modelo, la versión de Android y las capturas de
pantalla de los dos teléfonos para cada paso. Sin estas pruebas, Nearby **no
se declara verificado**, y la mesh necesita además tres o más teléfonos.
