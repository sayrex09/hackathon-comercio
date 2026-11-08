# 10 · Plan de lanzamiento por fases

Sin fechas: cada fase termina cuando se cumple su criterio de salida, no cuando pasa el tiempo. Toda fase conserva: no tocar `main`/`happyface`, no push ni migraciones remotas sin autorización, commits pequeños, respaldos verificables.

| Fase | Entrada | Trabajo | Salida (criterio verificable) | Estado hoy |
|---|---|---|---|---|
| **A — Diagnóstico** | repo y rama identificados | estos 12 documentos, matriz 11 | 12 docs escritos; P0/P1/P2 listados con evidencia | **HECHA** (2026-11-08, `5f4f2df`) |
| **B — Estabilización** | autorización para rama `fix/produccion-b` desde `5f4f2df` | OFF-01 cierre de sesión; T-04 precio en favores (migración local + pgTAP); UX-01/02/03; MOB-03; repetir integración local; CI-01 | `flutter analyze` 0; `flutter test` N/16/0 con N > 466; integración 16/0; pgTAP ≥ 104/0; sin P0 de código abiertos | pendiente de autorización |
| **C — Integración real** | staging autorizado | `supabase db push --dry-run` → `db push` al proyecto staging (`nuvdgkcbtdknjrtuxurm` u otro); `env/staging.json`; integración contra staging; APK release apuntando a staging | 7 tablas presentes (`check_remote_tables.py` 7/7); auth por correo y anónima funcionan; publicar + SOS + confirmar SOS contra staging; RLS probada desde cliente anon | **BLOQUEADA**: backend remoto vacío, requiere autorización |
| **D — Validación móvil** | APK release firmado contra staging | matriz 05 §5.4, offline 04 §4.4, protocolo 07 §7.3, TalkBack real; Nearby si hay 2.º teléfono | tablas rellenas con fecha/modelo/SHA; 0 fallos bloqueantes; línea base de rendimiento | pendiente (1 físico disponible, falta el 2.º) |
| **E — Beta cerrada** | D superada; política de privacidad y condiciones publicadas; consentimiento con versión real | 5–10 vecinos con consentimiento; guion 06 §6.3; monitoreo mínimo (ver abajo); canal de reporte | ≥ 2 semanas sin pérdida de operaciones, sin crash recurrente, hallazgos triados | pendiente |
| **F — Candidato** | E cerrada, P0/P1 cerrados | firma real; `versionCode` 2+; notas de versión; AAB; regresión completa U/I/DB/E/F; revisión de seguridad; plan de rollback probado | checklist 19 del encargo completa, cada punto con evidencia | pendiente |
| **G — Lanzamiento** | aprobación **humana explícita** | publicación por el responsable (no automática) | — | no autorizado |

## 10.1 Versionado y actualización

- `pubspec.yaml` `version: X.Y.Z+N`: `N` (`versionCode`) sube en **cada** APK repartido fuera del equipo, empezando en 2 para la primera beta; `X.Y.Z` semántico.
- `applicationId` `pe.ayni.app` **no cambia** (cambiarlo rompe actualizaciones).
- Notas de versión en `docs/ayni-2.0/releases/vX.Y.Z.md`: cambios, permisos nuevos, SHA-256 del APK/AAB, pruebas F ejecutadas.
- Estrategia de actualización en beta: APK por canal privado (enlace firmado o Play «pruebas internas»); la app muestra su versión en Perfil para que el vecino pueda leerla al reportar.

## 10.2 Rollback y recuperación

| Situación | Acción | Requisito previo |
|---|---|---|
| APK nuevo con fallo grave | redistribuir APK anterior (mismo keystore, `versionCode` menor → Android exige desinstalar: **avisar que se pierden datos locales**). Preferible: hotfix con `versionCode`+1 | guardar cada APK firmado con su SHA en `~/.config/ayni/release/apks/` (fuera del repo) |
| Migración de esquema local rompe | `onUpgrade` debe ser aditivo; probar v_anterior → v_nueva con base cifrada real antes de cada beta (ya se hace en familia) | T-07 |
| Migración remota rompe la web beta | antes de `db push`: `--dry-run` + revisión de compatibilidad con `main`; migraciones solo aditivas; estrategia de reversión escrita en el encabezado de cada SQL | 03 §3.4 |
| Pérdida del keystore | no hay recuperación de identidad de app en Play → copia cifrada del `.jks` y contraseña en gestor de contraseñas del responsable, fuera de Git | hoy: solo una copia local (P1) |

## 10.3 Monitoreo proporcional (Fase E)

Sin SDK de analítica de terceros en la beta. Mínimo viable y sanitizado:

- Tabla `incidentes_cliente` en staging (RLS: solo insertar el propio) con: versión, Android API, pantalla, `codigo AY0xx`, `hash(client_id)` — **nunca** texto libre, coordenadas, fotos, teléfonos ni tokens.
- Contadores locales en Perfil → «Enviar diagnóstico» manual por el usuario (opt-in).
- Panel: consulta SQL semanal de `incidentes_cliente` y de `publicaciones` con `estado='fallida'`.
- Si después se quiere Sentry/Crashlytics: evaluar en Fase F con política de retención ≤ 90 días y `beforeSend` que borre PII.

## 10.4 Documentos legales (bloquean E)

- Política de privacidad (qué se guarda local, qué sube, cifrado, Nearby opt-in, datos de menores solo locales y compartidos manualmente, retención, contacto).
- Condiciones de uso (no sustituye a emergencias oficiales — texto de §2 del encargo; alertas familiares legítimas; moderación).
- Texto de permisos para la ficha de tienda.
- Consentimiento del onboarding con versión y fecha reales (`onboarding_providers.dart:6` hoy `2026-11-borrador`).

Redacción: equipo humano; esta auditoría solo deja el inventario de datos (`docs/seguridad/2026-11-07-privacidad-y-permisos.md` y 02 §2.2).
