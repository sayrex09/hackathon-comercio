# Paso 5 — SQLite cifrado y sincronización offline-first

Estado verificado el 2026-11-07, en la rama `flutter/ayni-2.0`. No se tocó la PWA (`main` sigue en `f6835c7`) ni la base remota: toda la integración se hizo contra Supabase **local**.

## Qué se implementó

| Requisito | Implementación | Dónde |
|---|---|---|
| Tablas locales | `publicaciones` (caché y propias pendientes), `recursos_emergencia`, `reportes_sos`, `outbox` (creaciones), `acciones_pendientes` (aval, respuesta, estado) y `sync_estado` (lista cerrada `DatoSync`) | `lib/core/db/ayni_database.dart` |
| Registro familiar privado | Base **separada** con **clave propia**: miembros, contactos de emergencia y perfiles de búsqueda. Incluye borrado en cascada, borrado total (archivo + clave) y una ficha compartible que solo contiene los campos autorizados; los datos médicos nunca se incluyen por defecto | `lib/features/familia/data/` |
| Solo en el dispositivo | El módulo familia no importa Supabase, http ni el motor de sync, y lo comprueba un test estático. Además, `allowBackup=false` y `dataExtractionRules` impiden copiarlo por backup o por transferencia entre equipos | `test/familia/familia_aislamiento_test.dart`, `AndroidManifest.xml` |
| Cifrado y claves | SQLite3MultipleCiphers mediante `hooks.user_defines.sqlite3.source: sqlite3mc`. Cada base usa una clave aleatoria de 256 bits guardada en flutter_secure_storage (Android Keystore / iOS Keychain `first_unlock_this_device`), con `resetOnError: false` y un `storageNamespace` por base. **Si el motor no cifra, la base no se abre** (se comprueba `sqlite3mc_version()`). Si la clave existe pero no se puede leer, la app falla con error y no la regenera | `lib/core/db/cifrado.dart` |
| `SyncEngine` | Ping real a `/auth/v1/health`. Contra duplicados: single-flight, recuperación de operaciones en estado `enviando`, idempotencia remota y fusión por `client_id`. Backoff exponencial con jitter y tope | `lib/core/sync/sync_engine.dart` |
| Operaciones sin internet | `ColaOffline` escribe siempre primero en local, dentro de una transacción con la fila visible y su operación | `lib/core/sync/cola_offline.dart` |
| Offline ≠ emergencia | `ModoOperacion` trata como dimensiones independientes la conectividad (`sinRed`, `servidorInalcanzable`, `enLinea`) y la emergencia (solo la declara el servidor). Perder la red se muestra en gris, sin alarma. Una emergencia conocida se conserva sin red, marcada como "sin confirmar" | `lib/core/sync/modo.dart`, `estado_sync_card.dart` |

### Idempotencia: de dónde sale la garantía de "sin duplicados"

| Operación | Clave de idempotencia | Mecanismo en el servidor (sin cambios) |
|---|---|---|
| Publicar / SOS | `client_id` (uuid v4 generado en el teléfono) | `publicar`: `on conflict (client_id)` |
| Aval | (publicación, usuario) | `avalar`: `on conflict (publicacion_id, usuario_id)` |
| Respuesta | `id` = `op_id` generado en el cliente | PK de `respuestas`. Un reintento devuelve 23505, que el cliente interpreta como "ya aplicada" |
| Cambio de estado | — | `update` idempotente; si se encolan varios, se aplica el último |

### Política de reintentos

- **Sin red:** no consume intentos y nunca descarta una operación. Un SOS no se pierde por estar offline.
- **Error temporal** (5xx, 429, JWT caducado, códigos 08/40001/53): espera de 5 s × 2ⁿ, con tope de 15 min y jitter de ±20 %. Tras 8 intentos queda `fallida`: visible, y se reintenta con el botón ⟳.
- **Error permanente** (permisos, validación, `AY00x`): pasa a `fallida` de inmediato, sin reintentos automáticos.

## Pruebas y resultados

| Suite | Comando | Resultado |
|---|---|---|
| Unitarias y widget | `flutter test` | **55 pasan**, 8 omitidas (las etiquetadas `supabase-local`) |
| Supabase local (sync) | `flutter test --tags supabase-local --dart-define-from-file=env/local.json test/integration/sync_supabase_local_test.dart` | **5/5**: ping real (con puerto cerrado = no disponible), cola offline → reconexión con 2 filas en Postgres, reenvío con el mismo `client_id` que devuelve la misma fila, 23505 tratado como ya aplicada, AY001 marcado como fallida y cambio de estado |
| Android: persistencia | `tool/verificar_persistencia_android.sh` | Mismo APK, 2 arranques con `force-stop` entre ellos (PID 3926 → 4000). **SQLite3 Multiple Ciphers 2.6.1** en Android. Los datos de ambas bases y las dos claves del Keystore sobreviven al reinicio, y los archivos no contienen texto en claro |
| Android: E2E de sync | `tool/e2e_sync_emulador.py` | App real, modo avión real. 2 publicaciones creadas sin red → 0 filas en el servidor → reinicio sin red: siguen las 2 pendientes → reconexión: servidor **2 \| 2** (filas \| `client_id` distintos) → 3 × "Sincronizar ahora" + reinicio: sigue en **2 \| 2** y en local hay 2. Al terminar se borra su usuario (la base local vuelve a 22 publicaciones y 12 usuarios) |

Las capturas del E2E se guardan en `ayni_app/build/e2e_*.png` y no se versionan.

Comprobación independiente desde el host: los archivos extraídos del dispositivo tienen cabecera aleatoria y 0 apariciones de los marcadores. Las claves aparecen cifradas en `shared_prefs`, cada una en su namespace (`ayni_principal`, `ayni_familia`), sin ningún hex de 64 caracteres en claro. El paquete instalado no tiene el flag `ALLOW_BACKUP`.

## Qué NO está verificado o falta

- **iOS:** ni Keychain ni sqlite3mc están probados, porque requieren macOS.
- **Emergencia declarada en el emulador:** solo la cubren los tests unitarios y de widget. No se declaró ninguna emergencia en la base local durante el E2E.
- **UI de "Mi familia":** existen la capa de datos y sus tests, pero todavía no la pantalla.
- **Ubicación:** sin GPS. Las descargas y las publicaciones usan `UBICACION_DEMO` (la misma que la PWA).
- **Primer arranque sin red:** no hay sesión anónima, así que no se puede publicar. Se avisa con un mensaje.
- **Sync en segundo plano** (app cerrada, WorkManager/BGTask): no implementada. Ahora se sincroniza al arrancar, al recuperar la red, cada minuto en primer plano y con el botón ⟳.
- **Clave del Keystore ilegible:** la app muestra un error y no ofrece todavía la opción "reiniciar almacenamiento local".
- **Supabase alojado:** no se probó contra el remoto, a propósito. El ping envía `apikey`, como exige el gateway alojado.
- **Respaldo cifrado opcional de "Mi familia":** pendiente (es posterior, según la decisión 3).
