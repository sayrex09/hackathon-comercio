# 11 · Matriz de riesgos y bloqueadores

Estados: VERIFICADO · VERIFICADO PARCIALMENTE · PENDIENTE · BLOQUEADO. Evidencia: **U** unitaria/widget · **I** Supabase local · **E** emulador · **F** físico · **P** producción · **L** lectura. Fecha 2026-11-08, HEAD `5f4f2df`.

## 11.1 Bloqueadores P0 — impiden pasar de fase

| ID | Componente | Estado actual | Evidencia | Riesgo | Acción | Dependencias | Pruebas requeridas | Resultado posterior |
|---|---|---|---|---|---|---|---|---|
| P0-1 | Backend remoto / staging | BLOQUEADO: `nuvdgkcbtdknjrtuxurm` auth 200, **0/7 tablas** | `check_remote_tables.py` (P) | no se puede validar auth, publicar ni SOS reales; la app release apunta a un backend vacío | `db push --dry-run` y `db push` de las 7 migraciones a staging; `env/staging.json` | **autorización del usuario**; confirmar que ese proyecto es staging y no el de la web | `check_remote_tables.py` 7/7; integración contra staging | — |
| P0-2 | Validación en teléfono físico | PENDIENTE: ningún commit desde `bccb376` probado en F | — | regresiones de UI/offline invisibles para U | matriz 05 §5.4 + 04 §4.4 en `FQPFZXKVNVAMLFK7` | APK release firmado (existe) | tablas con fecha/modelo/SHA | — |
| P0-3 | Integración local tras P0 | PENDIENTE: 16 pruebas no repetidas en `5f4f2df` | último 16/0/0 en `6886781` (I) | cambios P0 pudieron romper sync | `flutter test test/integration --dart-define-from-file=env/local.json` | Supabase local activo (lo está) | 16/0/0 | — |
| P0-4 | Cola offline al cerrar sesión | VERIFICADO (L) como defecto: `cerrarSesion` solo `signOut`; motor filtra por `uid`; contador no filtra | `auth_repository.dart:90`, `sync_engine.dart:235,263`, `ayni_database.dart:286-290` | **SOS pendiente queda huérfano para siempre** = pérdida silenciosa de operación | OFF-01: aviso con conteo + marcado `fallida/sesion_cerrada` + cancelar | ninguna (solo cliente) | widget + I | — |
| P0-5 | Política de privacidad y condiciones | PENDIENTE: no existen en el repo; consentimiento `2026-11-borrador` | `git grep` (L); `onboarding_providers.dart:6` | beta con personas reales sin base legal; datos de menores | redacción humana (10 §10.4); inventario de datos en `docs/seguridad/2026-11-07-privacidad-y-permisos.md` | equipo | revisión humana | — |

## 11.2 P1 — antes de la beta cerrada

| ID | Componente | Estado | Evidencia | Riesgo | Acción | Dep. | Pruebas |
|---|---|---|---|---|---|---|---|
| P1-1 | `publicar_validado` acepta precio en favores | VERIFICADO (L) defecto | `publicar_validado.sql:99,123,131-135` (nota A) | favores con precio rompen la regla de producto; cliente lo impide, servidor no | migración aditiva que rechaza `precio` cuando `tipo='favor'` + pgTAP | compatibilidad con web beta (revisar que la web no envíe precio en favores) | pgTAP + I |
| P1-2 | `respuestas.client_id` idempotencia | VERIFICADO PARCIALMENTE | nota A | respuestas duplicadas al reintentar | índice único + `ON CONFLICT` en `responder_validado` | migración | pgTAP |
| P1-3 | Realtime columnas protegidas | VERIFICADO (I) con `realtime_probe.cjs` manual | S4 `20261107190000` | regresión silenciosa | automatizar en pgTAP | — | DB |
| P1-4 | Cuenta anónima sin límite | PENDIENTE | 03 | abuso / spam en staging | rate limit en Supabase Auth (ajuste de proyecto, no SQL) + límite de publicaciones/hora en RPC | staging | I |
| P1-5 | CI inexistente | PENDIENTE | `ls .github` vacío | regresiones sin detectar | CI-01, CI-02 | — | corre en PR |
| P1-6 | `FLAG_SECURE` en Mi familia | PENDIENTE | grep 0 | capturas con datos de menores | activar en rutas `/familia/**` | — | E |
| P1-7 | Nearby: requiere app abierta y no lo dice | VERIFICADO (L) | 05 §5.3 | expectativa falsa de rescate en segundo plano | MOB-02/UX-01 | — | U |
| P1-8 | Permisos Bluetooth sin `maxSdkVersion`/`neverForLocation` | PENDIENTE | Manifest 15-19 | revisión de tienda y permiso de ubicación innecesario en API 31+ | MOB-03 | — | manifest merge |
| P1-9 | APK 71,1 MB fat | medido | 07 | descarga pesada en datos limitados | `--split-per-abi` + AAB | — | medir |
| P1-10 | Versionado y notas | PENDIENTE: `1.0.0+1` | pubspec | no se distingue qué APK tiene cada vecino | 10 §10.1 | — | — |
| P1-11 | Rollback / copia del keystore | PENDIENTE: una sola copia local | `~/.config/ayni/release/` | pérdida de identidad de app | 10 §10.2 | responsable | — |
| P1-12 | Observabilidad | PENDIENTE: ninguna | — | incidentes de beta invisibles | 10 §10.3 | staging | I |
| P1-13 | Reinstalación con Keystore distinto | VERIFICADO PARCIALMENTE (código reinicia base y avisa) | `main.dart` `baseReiniciada` | pérdida de datos locales sin explicación | T-07 | físico | F |
| P1-14 | Menores usando la app | PENDIENTE | notas-D | sin aviso para tutores | texto en consentimiento | P0-5 | U |
| P1-15 | Escuchar ausente en Mi familia | VERIFICADO (L) | 06 UX-03 | accesibilidad desigual | reutilizar `AyniEncabezado` | — | U |
| P1-16 | iOS | PENDIENTE: `Info.plist` sin `UsageDescription`; no compilado | `grep -c` 0 | fuera del alcance Android actual; no distribuir iOS | documentar «Android only» en beta | — | — |

## 11.3 P2 — mejora continua

| ID | Componente | Acción |
|---|---|---|
| P2-1 | `minSdk` explícito | fijar tras definir parque |
| P2-2 | `flutter_tts` vendorizado | volver a pub.dev cuando haya versión sin KGP |
| P2-3 | Firma Ed25519 de mensajes Nearby | requisito previo de cualquier mesh |
| P2-4 | Contraste/tap target en todas las rutas | T-09 |
| P2-5 | Teclado | T-10 |
| P2-6 | `SQLITE_FULL`, `quick_check` | T-11 |
| P2-7 | Caché de teselas; pausa de sondeo en background | PERF-C/D |
| P2-8 | Snackbars 4 s | UX-07 |
| P2-9 | Paginación remota | PERF-03 |
| P2-10 | Archivos > 600 líneas (`familiar_form_screen` 1055, `inicio_screen` 730, `familia_repository` 728, `sync_engine` 668, `nearby_communication_service` 610) | dividir solo cuando se toquen por otra razón; no refactor por estética |

## 11.4 Bloqueados por recursos externos

| Qué | Por qué | Qué desbloquea |
|---|---|---|
| Nearby entre teléfonos, mesh | 1 solo Android físico; emulador sin BT/Wi-Fi Direct | segundo (y tercero para mesh) Android con GMS |
| Staging | autorización + confirmar proyecto | decisión del usuario |
| iOS | sin Mac/Xcode en el entorno | fuera de alcance |
| Figma / infografías | sin acceso | n/a para producción |

## 11.5 Lo que está bien y no debe tocarse por «mejorar»

Sin secretos en Git · HTTPS obligatorio en release · sesión en Keystore · SQLite cifrado con verificación · RLS en 6 tablas + privilegios por columna · RPC `SECURITY DEFINER` con `search_path` fijo · `allowBackup=false` · sin componentes exportados ni deep links · Nearby opt-in · mesh deshabilitada · Sonar/biometría inexistentes · SOS con estados honestos · 466/16/0 · `analyze` limpio · firma fuera del repo.
