# 12 · Resumen ejecutivo — Ayni 2.0, preparación para producción

**Fecha:** 2026-11-08 · **Rama auditada:** `integracion/v4-controlada` @ `5f4f2df` · **Fase:** A (diagnóstico). Sin cambios de código en esta fase. Sin push, sin migraciones remotas.

## Veredicto

**Ayni 2.0 NO está lista para producción.** Está lista para pasar a **Fase B (estabilización)** y, en paralelo, para desplegar el backend de **staging** que hoy no existe.

Lo que ya está bien resuelto (verificado hoy) es más de lo que el contexto del encargo suponía: la app no lleva secretos, exige HTTPS en release, guarda la sesión en el Keystore, cifra SQLite con clave verificada, tiene RLS en las 6 tablas con privilegios por columna, firma de publicación fuera del repo y una suite de 466 pruebas verdes. Los bloqueadores reales son de **integración, validación en dispositivos y operación**, no de código inseguro.

## Estado medido hoy

| Comprobación | Resultado | Evidencia |
|---|---|---|
| `flutter analyze` | 0 problemas | `$TMPDIR/pr_analyze.txt` |
| `flutter test` | **466 pasan / 16 omitidas / 0 fallan** | `pr_test.json` + `test_counts.py` |
| 16 omitidas | `test/integration/*` (requieren Supabase local); último resultado conocido 16/0/0 en `6886781`, **no repetido** tras los commits P0 | 10-ci-release.txt |
| Backend remoto `nuvdgkcbtdknjrtuxurm` | `auth/v1/health` 200, **0 de 7 tablas existen** (404 `PGRST205`) | `check_remote_tables.py` |
| Secretos rastreados en Git | ninguno (patrones `sb_secret_`, `service_role` JWT, claves privadas) | `git grep` |
| Licencias de dependencias directas | 100 % permisivas (MIT, BSD-2/3, Apache-2.0) | 11-licencias.txt |
| Pruebas en teléfono físico de los commits P0 | **ninguna** | — |
| CI | **no existe** `.github/workflows` | — |

## Bloqueadores P0 (impiden avanzar de fase)

| # | Bloqueador | Fase que bloquea | Doc |
|---|---|---|---|
| P0-1 | Backend remoto vacío: no hay staging contra el que probar auth, publicar ni SOS | C | 03 |
| P0-2 | Ningún cambio desde `bccb376` probado en teléfono físico (hay uno conectado) | D | 05 |
| P0-3 | Integración local (16 pruebas) no repetida tras los 7 commits P0 | B→C | 08 |
| P0-4 | Cerrar sesión con operaciones pendientes no avisa; el SOS en cola queda invisible para el usuario hasta que vuelva a entrar con la misma cuenta | B | 04 |
| P0-5 | Sin política de privacidad ni condiciones (consentimiento del onboarding dice `2026-11-borrador`) | E | 11 |

## Prioridades P1 (antes de beta cerrada)

Precio aceptado por el servidor en favores (migración local + test) · CI con formato/analyze/test/secretos/APK · cuenta anónima: límite por IP en remoto · iOS sin textos de permisos (fuera del alcance Android) · observabilidad mínima sanitizada · versionado y notas de versión · plan de rollback del APK · AAB y `--split-per-abi` (APK actual 71,1 MB) · `FLAG_SECURE` en «Mi familia».

## Capacidades experimentales (no operativas, correctamente aisladas)

- **Mesh multisalto:** deshabilitada por código (`MeshRelayDeshabilitado`, única implementación). ✔ aislada.
- **Nearby directo:** opt-in del usuario (`activacion_nearby.dart:50`), ACK solo del salto directo. **Sin prueba física** (hace falta 2 Android).
- **Sonar y biometría:** no existen en `lib/` (0 coincidencias). ✔ fuera de la app.

## Secuencia propuesta

1. **Fase B (local, sin servidor):** P0-4 (aviso de pendientes al cerrar sesión) → repetir integración local (P0-3) → CI mínimo.
2. **Fase C (requiere tu autorización):** `npx supabase db push --dry-run` y `db push` al remoto dev `nuvdgkcbtdknjrtuxurm` → `env/remoto.json` → integración contra remoto → APK release apuntando al remoto.
3. **Fase D:** matriz de pruebas en el teléfono físico (`FQPFZXKVNVAMLFK7`) con la lista de 10 escenarios offline (doc 04 §4.4).
4. **Fase E:** política de privacidad, consentimiento con versión real, beta con 5–10 vecinos.

Detalle y criterios de entrada/salida en `10-plan-lanzamiento.md`. Matriz completa en `11-riesgos-bloqueadores.md`.

**Push y producción: NO realizados.**
