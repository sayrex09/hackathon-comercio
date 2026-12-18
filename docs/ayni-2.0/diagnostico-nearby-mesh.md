# Diagnóstico técnico y plan — Nearby, Mesh y prueba física

Rama `flutter/ayni-2.0` (HEAD `08bf85b`, 42 commits por delante de `main`). `main` no se toca.
Fecha del diagnóstico: 2026-11-08. Todo lo marcado "verificado" tiene evidencia ejecutada en esta sesión.

## 1. Estado real por capa

Leyenda: **I** = implementado · **T** = pruebas automáticas (host) · **E** = probado en emulador · **F** = verificado en teléfono físico

| Capa | I | T | E | F | Evidencia / nota |
|---|---|---|---|---|---|
| Flutter (pantallas, router, shell) | ✅ | ✅ | ✅ | ❌ | `flutter analyze` limpio; `flutter test` 204 ✔ / 15 ⏭ / 0 ✘. En el Motorola edge 30 fusion (Android 14) la app está instalada (19:03) pero **nunca se abrió**: no existe `files/`. |
| Base local cifrada | ✅ | ✅ | ✅ | ❌ | Es **SQLite3 Multiple Ciphers** (`hooks.user_defines.sqlite3.source: sqlite3mc`), no SQLCipher de Zetetic. Clave de 256 bits (`Random.secure`) en Keystore vía `flutter_secure_storage`. En el emulador, `files/ayni.db` empieza con bytes aleatorios (no `SQLite format 3`) → cifrada en disco. Keystore físico sin probar. |
| Supabase (sync/outbox) | ✅ | ⚠️ | ? | ❌ | Las pruebas con el servidor falso pasan. Las **15 omitidas** son de integración con Supabase local (`test/integration/*`, `skip: saltar`): no está instalado el CLI de `supabase` (sí `docker`). `env/emulador.json` apunta a `10.0.2.2:54321`, que solo existe dentro del emulador. |
| Nearby v1 (directo, 1 salto) | ✅ | ✅ (simulado) | ❌ | ❌ | `nearby_connections ^4.3.0`, `Strategy.P2P_CLUSTER`. Hay pruebas con `TransporteFalso` y `RadioFalsa` (**radio en memoria, no hardware**). El emulador no tiene radio Nearby real, así que esto **solo se puede validar en dos teléfonos físicos**. |
| Mesh multisalto | ❌ (contratos) | ✅ (de lo deshabilitado) | — | — | `mesh_relay_engine.dart` solo contiene interfaces y `MeshRelayDeshabilitado`. El protocolo v1 rechaza `s`/`ms` ≠ 0. |
| Mensajes privados | ❌ | — | — | — | El protocolo v1 solo tiene `hola`, `sos` y `ack`. El sync **no** referencia tablas Nearby (comprobado con `grep` en `lib/core/sync`): hoy nada de Nearby sube a Supabase. |
| NerviSonar / sonar-phones | ❌ | — | — | — | Fuera de alcance. Ver §6. |

## 2. Revisión del código Nearby

**`transporte_nearby_connections.dart`** (adaptador del plugin)
- Bien: `P2P_CLUSTER` (M:N, adecuado para una futura malla), errores de `PlatformException` traducidos, y se detiene `advertising` si falla `discovery`.
- La limitación conocida está documentada: `sendBytesPayload` no devuelve el `payloadId`, así que la confirmación de entrega depende del ACK de aplicación. Es correcto.
- Permisos en tiempo de ejecución: `bluetoothScan/Advertise/Connect`, `nearbyWifiDevices` y `locationWhenInUse`. **No se comprueba que el servicio de ubicación esté activado**, y en Android ≤ 11 el descubrimiento falla sin él. El Motorola tiene Android 14, pero el segundo teléfono puede ser más antiguo.

**`nearby_communication_service.dart`** (máquina de estados por par)
- Fases: `encontrado → porConfirmar → aceptado → conectado → listo`. Hay código de emparejamiento visible en ambos lados, cola de pendientes con ACK y reintento, y búsqueda solo mientras no hay pares (ahorro de batería).
- **Defecto confirmado en simulación** (sonda temporal, ya borrada): si el `hola` del otro teléfono llega **antes** de nuestro `ConexionResultado(conectado)`, se descarta en silencio (línea 419: solo se aceptan bytes en `conectado`/`listo`). Como `hola` no se reintenta, el par queda para siempre en `conectado` con `dispositivo=null` y **nunca puede enviar SOS**. Resultado de la sonda: `fase=FasePar.conectado dispositivo=null`.
  - Probabilidad en hardware: baja (el plugin entrega los callbacks por un único canal y normalmente llega antes el resultado), pero no es nula, y la pérdida de un solo `hola` no tiene recuperación.
  - Corrección propuesta (pequeña, con prueba de regresión): guardar en búfer los bytes recibidos en la fase `aceptado` y procesarlos al pasar a `conectado`, y además reenviar `hola` si en N segundos el par no llega a `listo`.

**`protocolo_nearby.dart` / `almacen_nearby.dart`**
- Validación estricta: tamaño máximo, TTL ≤ 24 h (SOS 6 h), fechas no futuras, descripción recortada y minimización de datos (sin teléfono, sin autor y con coordenada aproximada).
- Ya existe el campo `s` (saltos) en el sobre: la v2 puede extenderlo sin romper la v1.

**`mesh_relay_engine.dart`**
- Los contratos están bien elegidos y se reutilizan tal cual: `PoliticaMesh` (maxSaltos, TTL, capacidad, batería mínima), `DecisionMesh` (`SoloEntregarLocal` / `Retransmitir` / `Descartar`), `RegistroVistos`, `AlmacenTransito`, `RegistroRevocaciones` y el proveedor de batería.

## 3. Prueba física: dos Android sin Internet (Nearby v1)

**Requisitos**
- Motorola edge 30 fusion (`ZY22G8FBCW`) y un segundo Android: **falta conseguirlo**; hoy solo hay un teléfono conectado.
- Build de depuración con un `env` que no apunte a `10.0.2.2` (por ejemplo `env/local.json` con la IP LAN, o vacío para un arranque sin conexión).
- Ambos en modo avión con **Bluetooth y Wi-Fi activados** y la ubicación encendida.
- `adb logcat -v time -s flutter:* NearbyConnections:* NearbyMessages:*` capturado por teléfono.

**Casos (registrar resultado, tiempo y log de cada uno)**

| # | Caso | Esperado |
|---|---|---|
| F1 | Primer arranque sin red | La app abre, crea la base cifrada y la sesión anónima local; no se cuelga esperando a Supabase. |
| F2 | Activar Nearby en ambos | Permisos pedidos una vez; cada uno ve al otro en ≤ 30 s. |
| F3 | Emparejar | El mismo código en ambas pantallas; ambos aceptan → `listo`. |
| F4 | Enviar SOS A→B | B lo muestra; A pasa a «confirmado» (ACK). |
| F5 | Distancias: 1 m, 10 m, 30 m y tras una pared | Anotar éxito, latencia y reconexiones. |
| F6 | Pantalla apagada / app en segundo plano / app cerrada | Documentar qué sobrevive (se espera que no sobreviva con la app cerrada, porque no hay servicio en primer plano). |
| F7 | Cortar y recuperar (alejarse y volver) | Reconexión y reenvío de los pendientes sin duplicados en B. |
| F8 | Reenviar el mismo SOS | B no lo duplica. |
| F9 | 30 min con Nearby activo | Batería (`dumpsys batterystats`) antes y después. |
| F10 | `adb run-as … head -c16 files/ayni.db` | Bytes no legibles → cifrado verificado en un teléfono físico. |

Criterio: solo se puede marcar «Nearby v1 verificado en físico» si F1–F4 y F7–F8 pasan en ambos sentidos (A→B y B→A).

## 4. Diseño Mesh v2 (Store-and-Forward) sobre la arquitectura existente

**Sobre (extensión compatible del v1)**
`{v:2, t, id, o (dispositivo origen), a (clave pública del autor), c, e (expira), s (saltos, mutable), ms (máx. saltos, firmado), d, f (firma)}`
- **Firma Ed25519** del autor sobre la serialización canónica de todo **excepto `s`**. Un relé no puede alterar el contenido, la caducidad ni `ms`; solo puede incrementar `s`, y si lo infla, el mensaje simplemente muere antes.
- La v1 sigue rechazando `v:2`, y la v2 acepta la v1 como «directo, 1 salto».

**Pipeline de recepción** (implementación real de `MeshRelayEngine`)
1. Validación del protocolo (la existente) + verificación de la firma.
2. `RegistroVistos` (deduplicación por `id`, con su propia caducidad = `e`) → duplicado ⇒ `Descartar`.
3. Caducado o revocado ⇒ `Descartar`.
4. Entregar en local (la UI existente de alertas recibidas).
5. Si `s+1 < ms`, el relé está habilitado por el usuario y la batería ≥ el mínimo ⇒ `Retransmitir` a los vecinos `listo` excepto a quien lo envió; si no ⇒ `SoloEntregarLocal`.

**Almacenamiento (migración de Drift v2 → v3 en la base cifrada existente)**
- `mesh_vistos(id PK, expira)`.
- `mesh_transito(id PK, bytes, expira, prioridad, recibido_en)`: acotada por `PoliticaMesh.capacidad`; cuando se llena, se desaloja primero lo que no es SOS y después lo más antiguo.
- Reutilizar `entregas_nearby` por (mensaje, vecino) para los reintentos con ACK salto a salto.
- La prueba de migración debe seguir el patrón de `migracion_nearby_test.dart`.

**Autorizaciones**
- El autor autoriza cada alerta para compartir (esto ya existe en v1) y, además, para retransmitir.
- Retransmitir es una opción del usuario («Ayudar a reenviar alertas cercanas»), desactivada por defecto.
- La confianza en las claves es TOFU tras el código de emparejamiento.
- Solo el autor puede revocar (con una firma sobre `revocar:id`).

**Mensajes privados**
- Cifrado de extremo a extremo para el destinatario (X25519 + AEAD). Los relés guardan bytes opacos.
- Tabla local `mensajes_privados`. **Nunca** entran en la `outbox`/sync.
- Subir algo a Supabase requiere un consentimiento explícito por mensaje (bandera `consentimiento_subida` + un diálogo), y se cubre con una prueba que demuestre que el sync no los envía sin esa bandera.

**Dependencia nueva requerida:** `cryptography` (Ed25519/X25519 en Dart puro) o `sodium_libs`. Es una decisión pendiente de aprobación.

**Pruebas**
- Ampliar `RadioFalsa` con topología (alcance por pares) para simular una línea A–B–C donde A y C no se ven.
- Casos: entrega en dos saltos, deduplicación con ciclos (A–B–C–A), TTL, `ms`, firma alterada, revocación, batería baja y capacidad llena.
- Todo esto queda etiquetado como **SIMULADO**. Para declarar la malla funcional hacen falta **≥ 3 teléfonos físicos** (decisión ya escrita en `mesh_relay_engine.dart`).

## 5. Plan incremental

| Fase | Contenido | Puerta de salida |
|---|---|---|
| 0 | Conseguir el 2.º teléfono y preparar un `env` para dispositivo físico | `adb devices` muestra 2 físicos |
| 1 | Corregir el `hola` temprano y añadir reintento de `hola` (+ prueba de regresión) y aviso si la ubicación está apagada | analyze limpio, suite verde, commit en la rama |
| 2 | Ejecutar F1–F10 y registrar los resultados en `docs/ayni-2.0/prueba-fisica-nearby.md` | Tabla con resultados reales |
| 3 | Corregir los fallos reales de F1–F10 (cada uno con prueba) | Repetir los casos fallidos en físico |
| 4 | Protocolo v2 (sobre, firma, verificación) sin retransmisión | Pruebas de compatibilidad v1↔v2 |
| 5 | `MeshRelayEngine` real + tablas v3 + `RadioFalsa` con topología | Pruebas simuladas verdes, etiquetadas SIMULADO |
| 6 | Prueba con 3+ teléfonos (línea y ciclo) | Solo entonces se habla de «mesh verificada» |
| 7 | Mensajes privados E2E, solo en local | Prueba de «nunca en la outbox» |

Con el corte del domingo a las 17:00, lo realista es llegar a las **fases 0–3**. La malla (fases 4–7) se presenta como diseño, no como funcionalidad.

## 5 bis. Actualización 2026-11-08 — rama `feat/nearby-prueba-fisica`

La rama parte de `flutter/ayni-2.0` (`1df9c2f`). Entre esa rama y `feat/ayni-ui-rediseno`, el código de `lib/core/nearby` y `test/core/nearby` es idéntico.

**Fase 1, hecha (solo host).**
- `hola` temprano: el defecto se reprodujo con una prueba que falló antes de la corrección (`fase=conectado`). Los bytes que llegan en `aceptado` se guardan en un búfer (máx. 8) y se procesan al pasar a `conectado`, después de encolar el `hola` propio. Los bytes que llegan antes de aceptar se siguen descartando, y una prueba lo comprueba.
- Reintento de `hola`: hasta 3 intentos si el transporte no confirma la transferencia.
- `aceptar` con error del plugin: antes el par se quedaba para siempre en `aceptado`. Ahora vuelve a `porConfirmar` y muestra el error.
- Resultado: `flutter test` pasa de 217 a 221 ✔ (16 omitidas, 0 fallos) y `flutter analyze` no da avisos.
- **No hecho:** el aviso de ubicación apagada. Se deja para después de F2: el texto del error genérico ya pide encenderla, y no se sabe si el Motorola (Android 14) la necesita.

**Fase 0/2, preparada pero no ejecutada.** Están listos `tool/prueba_fisica_nearby.sh` (excluye emuladores y no desinstala) y la plantilla `prueba-fisica-nearby.md`. Hoy `adb devices` solo muestra `emulator-5554`.

**Hallazgos adicionales que afectan a la v2** (no son fallos de la v1):
1. `maxMensajesPorMinuto = 30` por endpoint, y cuenta también los ACK. Un relé que vacíe una cola de más de 30 mensajes sería cortado por su vecino. En la v2, el límite debe aplicarse por origen firmado y por tipo, y los ACK deben llevar su propio contador.
2. `maxEntrantesGuardados = 200` desaloja el mensaje más antiguo sin mirar el tipo. En la v2 hay que desalojar primero lo que está en tránsito y no es SOS (ya está previsto en §4).
3. No hay servicio en primer plano. Con la app cerrada no hay Store-and-Forward, y F6 lo medirá. Un relé real necesita un `ForegroundService` de tipo `connectedDevice`, con una notificación visible y la opción de apagarlo.
4. Identidad: `o` es un id aleatorio sin relación con ninguna clave, así que un `hola` puede declarar cualquier id. En la v2 conviene que `o` = los primeros 16 bytes de SHA-256 de la clave pública Ed25519: un id autocertificado, que no se puede reclamar sin la clave privada. Eso refuerza el TOFU de §4.
5. `_recibidos` (ids de payload en el transporte) crece sin límite mientras dura la sesión. Es menor, pero conviene acotarlo en la v2, que tendrá más tráfico.

## 6. NerviSonar (sonar-phones): módulo experimental futuro, no se incorpora

- Repositorio: `VALKYR3000/sonar-phones`. Un solo commit (2026-11-07) y 0 estrellas.
- Arquitectura: servidor Python (`server.py`, websockets + HTTPS autofirmado) más los navegadores de los teléfonos como micrófono y altavoz (`static/index.html`, `radar.html`). El procesamiento ocurre en el servidor, no en el teléfono.
- Algoritmos presentes: chirp + envolvente/correlación (`chirp`, `envelope`, `train_score`, `peak`); distancias → posiciones con MDS y alineación (`mds`, `embed`, `align`); retroproyección en rejilla (`backproject`); y un mapa de atenuación por enlaces (`link_attenuation`, `block_map`).
- `test_sim.py`: **no contiene funciones `test_`**; es una simulación, no una suite de pruebas.
- **Licencia: ninguna** (no hay fichero `LICENSE` y la API de GitHub devuelve `license: null`). Por defecto, todos los derechos están reservados: **no se puede reutilizar el código** sin un permiso escrito del autor. Como mucho se pueden reimplementar ideas públicas (TDoA/chirp, MDS) desde la literatura.
- Riesgos: la latencia de audio en Android varía entre modelos, el AEC y el AGC alteran la señal, hay ruido ambiental, el micrófono continuo consume batería, y existen implicaciones de privacidad y de permisos.
- **No se debe anunciar detección de personas atrapadas.**
- Estado en AYNI: solo documentado; no se toca ningún módulo.
