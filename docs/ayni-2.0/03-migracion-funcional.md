# Paso 6 — Migración funcional de la PWA a Flutter (Android)

Estado verificado el 2026-11-07 en la rama `flutter/ayni-2.0`.

- **PWA:** `main` sigue en `f6835c7`. No hay cambios fuera de `ayni_app/` y `docs/ayni-2.0/`; se comprueba con `git diff --name-only main..HEAD -- . ':!ayni_app' ':!docs/ayni-2.0'`, que devuelve una lista vacía.
- **Supabase remoto:** no se tocó. Las pruebas se hicieron contra Supabase **local** con la clave publishable.
- **Supabase local:** quedó en su línea base: 22 publicaciones, 12 usuarios y 1 emergencia (`e8ba3d33`, inactiva). La única respuesta que hay la creó la PWA abierta en `localhost:3000` durante la sesión, con un usuario ya existente, y no la generó esta prueba.

## Commits del paso 6

| Commit | Funcionalidad |
|---|---|
| `e316b22` | Ubicación. Geolocator con permiso bajo demanda. No escribe en el perfil remoto |
| `be52a3b` | Comunidad. Catálogo, caché consultable sin red, cola y API sobre las RPC existentes |
| `bfb7ff7` | Servicios. Búsqueda y filtros sin red, publicar, detalle (el contacto solo aparece si el servidor lo autoriza) y cola con reintento |
| `a95172a` | SOS. Dos toques y estados comprobables; nunca muestra «entregado» |
| `ef69dcb` | Mapa. flutter_map con ubicación propia, radio, precisión y marcadores con las coordenadas que entrega el servidor |
| `55be010` | Moderación. Declarar y cerrar emergencias. El rol sale de `mi_perfil` y el control real es el 42501 del servidor |
| `0aafbc1` | Mi familia. Funciona sobre SQLite cifrado local |
| `632a9fd` | Perfil. Edita nombre y teléfono y avisa de que la ubicación no se guarda |
| `a7f6733` | App. Navegación, banda «sin conexión» independiente de la emergencia y arnés de pruebas |
| `9c2ee8e` | Pruebas de UI |
| `820aa8b` | Integración contra Supabase local |

Revisión previa a los commits:
- Cada commit pasó un escaneo del diff staged en busca de JWT, claves secretas y publishable de Supabase y del rol de servicio, sin coincidencias. También pasó `flutter analyze` sobre el árbol aislado.
- No se commitearon `env/*.json` ni `.env.local`.
- 4 archivos que solo tenían cambios de `dart format` se revirtieron. En 2 archivos mixtos se aplicaron solo los cambios reales.

## Resultados de las pruebas

| Suite | Comando | Resultado |
|---|---|---|
| Análisis | `flutter analyze` | Sin problemas |
| Unitarias y de widgets | `flutter test --exclude-tags supabase-local` | **92 pasan, 0 fallan.** Las 8 de integración se excluyen por etiqueta |
| Integración con Supabase local | `flutter test -j 1 --tags supabase-local --dart-define-from-file=env/local.json test/integration/` | **15/15**, de las cuales 7/7 son del paso 6 |
| Persistencia en Android | `tool/verificar_persistencia_android.sh` | 2 arranques con `force-stop`. Motor: SQLite3 Multiple Ciphers 2.6.1. Tras el reinicio siguen `outbox=1`, `publicacion=1`, `miembros=1` y `contactos=1` |
| APK debug | `flutter build apk --debug --dart-define-from-file=env/emulador.json` | OK, 246 MB |
| APK release | `flutter build apk --release --dart-define-from-file=env/emulador.json` | OK, 67,4 MB, sha256 `1315f6b25106bcfe…` |

Detalle de las pruebas de integración del paso 6 (`paso6_supabase_local_test.dart`):
- **SOS offline.** El SOS se envía al servidor y se crea 1 sola fila por `client_id`. Al reenviarlo, el servidor devuelve la misma fila.
- **Privacidad.** Un usuario ajeno no autorizado ve la ubicación aproximada y no ve el contacto. El contacto aparece cuando el servidor lo autoriza.
- **Moderación.** Un vecino recibe **42501** al declarar o cerrar una emergencia. Un moderador puede hacerlo.
- **Perfil.** `mi_perfil` refleja la edición de nombre y teléfono. Un usuario no puede cambiarse el `rol`.
- **Limpieza.** Las emergencias y los usuarios de prueba se borran por id exacto con `tool/limpiar_prueba_local.sh`.

Detalle del APK release (`aapt2` y `unzip`):
- `pe.ayni.app` versión 1.0.0, `targetSdk` 36.
- Permisos: `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` y `ACCESS_NETWORK_STATE`. **No pide ubicación en segundo plano.**
- `allowBackup=false`.
- Incluye `libsqlite3mc.so` en arm64-v8a, armeabi-v7a y x86_64.
- **Está firmado con la clave de depuración.**

## Recorrido en el emulador `ayni_api36` (Android 16, API 36)

La prueba se hizo con la app real (APK debug), con modo avión real, coordenadas simuladas con `adb emu geo fix` y Supabase local en `10.0.2.2`. Las capturas no se versionan: están en `~/.hermes/cache/scratch/emu/`, numeradas de `01` a `29`.

| # | Paso | Resultado observado |
|---|---|---|
| 1 | Arranque limpio (`pm clear`) | Inicio en línea con sesión anónima |
| 2 | Pulsar «Usar mi GPS» | El diálogo de permiso del sistema aparece **solo** tras la acción del usuario |
| 3 | Denegar el permiso y volver a intentarlo concediendo «While using the app» | La app tolera la denegación. Después: `LOCATION: granted`, sin permiso de segundo plano |
| 4 | Coordenadas de Lima y luego de Miraflores | Muestra «GPS ±5 m · precisión alta». Al cambiar la posición, el mapa se recentra y carga los marcadores cercanos |
| 5 | Servicios: detalle de «Gasfitería a domicilio» | Muestra el contacto, porque es una oferta pública y `publicacion_detalle` lo autoriza |
| 6 | Favores: una publicación que pide ayuda | Muestra la ubicación «(aprox.)» |
| 7 | Modo avión | Aparecen a la vez la banda gris «Sin conexión · ves lo guardado en el teléfono» y «No hay emergencia declarada»: son estados independientes |
| 8 | SOS «Adulto mayor» sin red | Muestra «**Guardado solo en este teléfono · aún NO enviado**». En el servidor hay 0 filas. «Sincronizar ahora» sin red mantiene 1 pendiente y 0 filas |
| 9 | Reconexión | La cola queda vacía y el SOS pasa a «**Recibido por el servidor a las 15:40**». En el servidor: 1 fila y 1 `client_id` |
| 10 | Dos SOS más («Herido» y «Sin agua») sin red, con cierre forzado y reapertura sin red | Ambos siguen como «aún NO enviado». En el servidor sigue habiendo 1 fila |
| 11 | Reconexión, 4 × «Sincronizar ahora», cierre forzado y otra sincronización | En el servidor: **3 filas, 3 `client_id` distintos**. La UI marca los tres como «Recibido por el servidor» |
| 12 | Perfil: editar nombre y teléfono | En el servidor queda `Rosa Emulador\|987654321\|vecino`. `perfiles.ubicacion` sigue **NULL** después de usar el GPS y enviar SOS |
| 13 | Moderación con rol vecino | El acceso a Moderación no aparece en Inicio |
| 14 | Rol cambiado a `moderador` en la base local y app reiniciada | Aparece el acceso. «Declarar emergencia» crea la fila en el servidor |
| 15 | Emergencia activa | Aparecen el tema rojo y la franja «EMERGENCIA: …» |
| 16 | Emergencia activa y modo avión a la vez | Se ven ambas bandas: la roja de emergencia y la gris de sin conexión, con «Sin conexión · última confirmación 15:42» |
| 17 | Rol cambiado a `vecino` e intento de «Cerrar» desde la pantalla ya abierta | Mensaje «No tienes permiso para esta acción.» y en el servidor la emergencia sigue `activa=t`: el 42501 funciona |
| 18 | Cerrar la emergencia como moderador | Mensaje «Emergencia cerrada.», `activa=f` y la app vuelve al modo normal |
| 19 | Mi familia: añadir a «MARCADORFAM Rosa» (abuela, ORH+, con alergia) | Se muestra en la lista y sigue ahí tras reiniciar la app |

### Mi familia: solo en SQLite cifrado (comprobación desde el host)

Se cerró la app (`force-stop`) para que no quedaran archivos WAL y se leyó el sandbox con `run-as`:

- `files/familia.db` (28 KB) y `files/ayni.db` empiezan por bytes aleatorios, no por la cabecera `SQLite format 3`.
- Los marcadores `MARCADORFAM` y `ALERGIAPENICILINA` aparecen **0 veces** en todos los archivos del sandbox: 133 MB leídos, que incluyen `shared_prefs`, las bases y los assets. Como control positivo, la misma lectura sí encuentra cadenas como `flutter`, así que la búsqueda funciona.
- Los marcadores aparecen 0 veces en logcat.
- En Supabase local no hay tablas familiares, y los marcadores aparecen 0 veces en un `pg_dump --data-only`.

## Clasificación

| Funcionalidad | Estado | Evidencia y límites |
|---|---|---|
| Inicio y navegación | **VERIFICADA** | Tests de widgets y emulador |
| Servicios: lista, filtros, detalle y contacto autorizado | **VERIFICADA** | Integración (privacidad y contacto) y emulador |
| Favores y ubicación aproximada | **VERIFICADA** | Integración y emulador «(aprox.)» |
| Mapa | **VERIFICADA PARCIALMENTE** | Funciona en el emulador con GPS simulado. Las teselas de OSM requieren red y no hay mapa offline. La precisión real necesita un teléfono físico |
| Permiso y privacidad del GPS | **VERIFICADA PARCIALMENTE** | Permiso bajo demanda, denegación tolerada, sin segundo plano y sin escritura en el perfil. En el emulador, el proveedor *fused* solo da posición si se acepta «Location Accuracy» de Google; con «No thanks» la app agota el tiempo y lo indica. Falta probarlo en un teléfono físico y sin servicios de Google |
| SOS offline: sin «entregado» falso y sin duplicados | **VERIFICADA** | Emulador (pasos 8 a 11), integración y tests de UI. Solo se considera recibido cuando el servidor lo confirma |
| Conectividad y emergencia como estados independientes | **VERIFICADA** | Emulador (pasos 7, 15 y 16) y tests |
| Sincronización y reconexión | **VERIFICADA** | Emulador con modo avión real, cierres forzados y sincronizaciones repetidas, más la integración |
| Moderación: declarar, cerrar y 42501 | **VERIFICADA** | Integración y emulador con los dos roles. El rol se cambió con SQL **solo en la base local**, porque no hay pantalla de asignación de roles |
| Perfil: edición | **VERIFICADA** | Integración y emulador. El rol no se puede editar |
| Mi familia solo en SQLite cifrado | **VERIFICADA** | Comprobación del sandbox, de Supabase local y del test de aislamiento |
| Persistencia de bases y claves en el Keystore | **VERIFICADA** | Script de persistencia en el emulador |
| APK debug y release | **VERIFICADA PARCIALMENTE** (paso 7.2) | El release se firma con la clave de publicación, que está fuera del repo; firma verificada con `apksigner` (ver `firma-release.md`). Falta ejecutar el release completo: con `http://10.0.2.2` muestra a propósito el aviso de configuración que exige https |
| Sesión de Supabase en el dispositivo | **VERIFICADA** (paso 7.1) | La sesión está en el Keystore (`AlmacenSesionSegura`). La migración desde `SharedPreferences` conserva al usuario y deja 0 tokens en claro, tanto en el sandbox como en logcat. Cierre de sesión, nuevo inicio y recuperación tras reinicio comprobados en el emulador |
| Respaldo cifrado opcional de Mi familia | **PENDIENTE** | No implementado |
| Login con Google y OTP | **PENDIENTE** | Requiere deep links y credenciales OAuth |
| Biometría | **PENDIENTE** | No implementada |
| iOS | **PENDIENTE** | Requiere macOS. La arquitectura no depende de Android salvo en `proveedor_gps` y el manifest |
| Nearby (comunicación directa) | **VERIFICADA PARCIALMENTE** (paso 7.3) | Lógica, UI y migración v1 → v2 verificadas. En el emulador, el plugin arranca, anuncia y busca. **Entre dos teléfonos: PENDIENTE (hardware).** Ver `nearby.md` |
| Mesh multisalto | **NO IMPLEMENTADA** (por decisión) | Solo interfaces y `MeshRelayDeshabilitado`. Requiere 3 o más teléfonos |

## Qué requiere teléfonos físicos

- Precisión real del GPS, comportamiento en interiores y en dispositivos sin servicios de Google.
- Nearby Connections (descubrimiento, conexión y mensajes) entre 2 Android. Antes de declarar interoperabilidad con iOS hay que probar con un iPhone.
- Rendimiento y consumo de batería con la cola y los reintentos en un teléfono de gama baja.
- Comportamiento del Keystore tras actualizar el sistema o cambiar el bloqueo de pantalla.

## Cómo repetir el recorrido

1. Ejecutar `source ~/development/ayni-env.sh`, tener Supabase local levantado y arrancar el emulador `ayni_api36`.
2. Compilar e instalar: `flutter build apk --debug --dart-define-from-file=env/emulador.json` y `adb install -r`.
3. Guardar `select now()` antes de empezar. Al terminar, borrar por id exacto los usuarios con `created_at >=` ese instante, borrando antes sus emergencias (`creado_por` es `on delete set null`).
4. Comprobar los conteos `publicaciones/auth.users/emergencias`. El valor esperado es `22/12/1`.
