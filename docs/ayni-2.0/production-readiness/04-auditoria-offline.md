# 04 · Auditoría offline-first (SQLite cifrado y sincronización)

## 4.1 Diseño encontrado

| Pieza | Archivo | Resumen |
|---|---|---|
| Base comunitaria | `core/db/ayni_database.dart` (drift, `schemaVersion` con `onUpgrade` v1→v4) | `outbox`, `acciones_pendientes`, `publicaciones_cache`, `estado_sync`, `directorio_cache`, `recursos_cache` |
| Base familiar | `features/familia/data/familia_database.dart` | archivo aparte, clave aparte, migración v1→v3 probada sobre archivo cifrado (`familia_solicitudes_test.dart:198`, `familia_formulario_test.dart:523`) |
| Cifrado | `core/db/cifrado.dart` | SQLite3MultipleCiphers (`hooks.user_defines.sqlite3.source: sqlite3mc`); clave de 32 bytes aleatorios por base en `flutter_secure_storage`; `abrirBaseCifrada` **comprueba** que el cifrado aplica y se niega a abrir en claro (`:122-147`) |
| Cola | `core/sync/cola_offline.dart` | toda escritura va primero a `outbox`/`acciones_pendientes` con `client_id` UUID y `autor_id` |
| Motor | `core/sync/sync_engine.dart` | backoff 5 s → 15 min; al arrancar, `enviando` → `pendiente` (`:105-113`); envía solo las filas del `uid` actual (`:220-235,263`); fusión por `client_id` (`:540-545`) |
| Modos | `core/sync/modo.dart` | normal / sin internet / emergencia; «sin internet» ≠ emergencia (`:97-103`) |

## 4.2 Matriz (§7 del encargo)

| Punto | Estado | Evidencia |
|---|---|---|
| Cifrado de bases | VERIFICADO (U) | `cifrado_test.dart`, familia tests sobre archivo cifrado |
| Gestión de claves | VERIFICADO (U) | Keystore vía `flutter_secure_storage`; `storageNamespace` separa app/familia |
| Pérdida de clave | VERIFICADO PARCIALMENTE | si la clave no abre la base, se reinicia la base y `main.dart` pasa `baseReiniciada` para avisar; **no probado en E/F** (restaurar APK con otro Keystore) |
| Integridad de archivo | VERIFICADO PARCIALMENTE | `PRAGMA integrity_check` no se ejecuta; se confía en SQLite |
| Migraciones locales | VERIFICADO (U) | `onUpgrade` v1→v4 con pruebas; familia v1→v3 |
| Operaciones pendientes | VERIFICADO (U+I) | estados `pendiente / enviando / enviada / fallida` |
| Conflictos | VERIFICADO (U+I) | servidor gana por `client_id`; sin edición concurrente (no hay edición de publicaciones) |
| Reintentos | VERIFICADO (U) | backoff exponencial, reinicio al reconectar |
| Duplicados | VERIFICADO (U+I) | `client_id` único + `ON CONFLICT` (DES-08) |
| Errores permanentes | VERIFICADO (U) | `fallida` tras error 4xx no recuperable; se muestran en «resumen-cola» |
| Recuperación tras cierre forzado | VERIFICADO (U), **PENDIENTE (F)** | `enviando` → `pendiente` al iniciar; falta prueba real con `am force-stop` |
| Reinicio del dispositivo | PENDIENTE (F) | no probado |
| Cambio de cuenta / cierre de sesión | **BLOQUEADOR P0-4** (ver abajo) | — |
| Desinstalar / restaurar | VERIFICADO (L) | `allowBackup=false` → al desinstalar se pierde todo salvo la cuenta de Supabase; comportamiento esperado y debe decirse en la política de privacidad |
| Falta de espacio | PENDIENTE (P2) | sin manejo de `SQLITE_FULL`; el error cae en `textoDeError` genérico |
| SOS: estados honestos | VERIFICADO (U) | `guardado localmente` → `recibido por N celulares cercanos` (solo con ACK, `9fee093`) → `recibido por el servidor` → `atendido`. Nunca se marca entregado por estar en SQLite |

## 4.3 Bloqueador P0-4 — pendientes huérfanos al cerrar sesión

**Hecho verificado por lectura:**

1. `cerrarSesion()` = `signOut()` y nada más (`auth_repository.dart:90`, `auth_providers.dart:53-57`).
2. Al volver a entrar, la app crea una **sesión anónima nueva** con otro `uid`.
3. El motor solo envía filas con `autor_id == uid actual` (`sync_engine.dart:235,263`).
4. El contador «N pendientes» cuenta **todas** las filas no fallidas, sin filtrar por autor (`ayni_database.dart:286-290`).

**Consecuencia:** un SOS o publicación creado sin internet por la cuenta A, seguido de cerrar sesión, queda para siempre en SQLite: el usuario ve «1 pendiente» que nunca se envía, y el servidor nunca lo recibe. Es exactamente la «pérdida silenciosa de operaciones offline» que el criterio §19 prohíbe. La hoja de confirmación de cerrar sesión no lo advierte (`perfil_screen.dart:18-30`).

Severidad P0 porque afecta al SOS. Probabilidad media (hay que cerrar sesión con cola llena), pero el coste es un SOS perdido.

**Corrección propuesta (Fase B, solo cliente, sin migración de servidor):**

- Antes de `signOut`: contar pendientes del `uid` actual; si > 0, la hoja dice «Tienes N avisos sin enviar. Si cierras sesión no se enviarán. ¿Esperar a tener internet o descartarlos?» con opción de cancelar.
- Si el usuario confirma: marcar esas filas como `fallida` con motivo `sesion_cerrada` para que aparezcan en «resumen-cola» como descartadas (no desaparecen en silencio).
- Prueba widget: cola con 1 SOS pendiente → tocar `cerrar-sesion` → aparece aviso con «1»; confirmar → fila `fallida`; cancelar → sesión sigue.
- Prueba de integración local: crear SOS offline, cerrar sesión, entrar con la **misma** cuenta por correo → el SOS se envía (ya funciona hoy porque el `uid` coincide — hay que fijarlo con una prueba).

## 4.4 Pruebas críticas exigidas (§7 «Reproducir») — plan de Fase D

| # | Escenario | Hoy | Cómo se verificará (teléfono físico `FQPFZXKVNVAMLFK7`) |
|---|---|---|---|
| 1 | Publicación sin internet | U | modo avión → publicar → `adb shell dumpsys` no aplica; comprobar en «Mis publicaciones» estado «guardado» |
| 2 | SOS sin internet | U, E | modo avión → SOS → pantalla de estado «guardado localmente» |
| 3 | Cierre forzado | U | `adb shell am force-stop pe.ayni.app` → abrir → pendiente sigue |
| 4 | Reinicio | — | `adb reboot` → abrir → pendiente sigue, base abre cifrada |
| 5 | Recuperar la app | U | tras 3 y 4 |
| 6 | Mensajes pendientes visibles | U | «resumen-cola» muestra N |
| 7 | Reconectar | U | quitar modo avión → sync automático ≤ 5 s + backoff |
| 8 | Sincronizar repetidamente | U, I | forzar sync 3 veces |
| 9 | Sin duplicados | U, I | `select count(*) from publicaciones where client_id=…` = 1 en staging |
| 10 | Ningún pendiente desaparece | U | contador antes = enviados + fallidos después |

Resultado se registrará en `05-auditoria-mobile.md` §5.4 con SHA del APK y fecha. Hasta entonces: **VERIFICADO PARCIALMENTE (U/I), PENDIENTE (F)**.

## 4.5 Acciones

| ID | Prioridad | Acción | Prueba |
|---|---|---|---|
| OFF-01 | **P0** | Aviso y marcado de pendientes al cerrar sesión (§4.3) | widget + integración local |
| OFF-02 | P0 | Repetir `flutter test test/integration` con Supabase local (16 pruebas) tras los commits P0 | 16/0/0 |
| OFF-03 | P1 | Ejecutar la matriz §4.4 en el físico | tabla con resultados |
| OFF-04 | P2 | `PRAGMA quick_check` al abrir; si falla, avisar y ofrecer reinicio | unit |
| OFF-05 | P2 | Manejo explícito de `SQLITE_FULL` → mensaje «sin espacio» | unit |
