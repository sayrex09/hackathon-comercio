# 09 · CI/CD y control de calidad

## 9.1 Estado

- **No existe** `.github/workflows/` ni en la raíz ni en `ayni_app/` (verificado 2026-11-08).
- Todas las pruebas se ejecutan localmente; la evidencia vive en `~/.hermes/cache/scratch` y en estos documentos.
- Firma: `key.properties` y `.jks` fuera del repo (`~/.config/ayni/release/`), `.gitignore` cubre `env/*.json` y `key.properties`. ✔

## 9.2 Pipeline propuesto (GitHub Actions) — sin despliegue

Un solo workflow `ayni-ci.yml` disparado en `pull_request` y `push` a ramas `integracion/**`, `flutter/**`, `fix/**`. **Nunca** en `main` ni `happyface` hasta que el equipo lo acuerde (son ramas compartidas con la web).

| Job | Pasos | Puerta (falla el PR si…) |
|---|---|---|
| `formato` | `dart format --output=none --set-exit-if-changed lib test` | hay archivos sin formatear |
| `analisis` | `flutter analyze --fatal-infos` | cualquier aviso |
| `test` | `flutter test --reporter json` → script `test_counts.py` | fallos > 0, o **omitidas ≠ 16** (cambio de omitidas requiere actualizar el número a mano en el workflow) |
| `integracion` | `supabase start` (CLI en runner), `flutter test test/integration --dart-define-from-file=env/ci.json` | fallos > 0 |
| `pgtap` | `supabase test db` | fallos > 0 |
| `secretos` | `gitleaks detect --redact` sobre el historial del PR | cualquier hallazgo |
| `dependencias` | `flutter pub outdated --json` (informativo) + `osv-scanner --lockfile pubspec.lock` | vulnerabilidad crítica/alta |
| `apk-debug` | `flutter build apk --debug --dart-define-from-file=env/ci.json` + subir artefacto | no compila |
| `apk-release-sin-firma` | solo en tag `v*`: `flutter build apk --release --split-per-abi` **con `AYNI_FIRMA_DEBUG=1`** (nunca distribuir), publica tamaño por ABI como comentario | no compila; tamaño arm64 > 40 MB avisa |

`env/ci.json`: URL `https://ci.invalid` y anon key ficticia **no secreta** (solo para que `Env.validar` pase); la integración usa las claves locales que imprime `supabase start`.

### Lo que el pipeline NO hace (a propósito)
- No firma con la clave de publicación. La firma real se hace en la máquina del responsable con `key.properties` local (Fase F). Si algún día se mueve a CI: secreto en GitHub Environments con aprobación manual, nunca en el repo.
- No hace `supabase db push`. Las migraciones remotas son manuales y autorizadas (ver 03 y 10).
- No publica en Play.

## 9.3 Puertas de calidad fuera de CI

| Puerta | Cuándo | Criterio |
|---|---|---|
| Revisión de PR | cada PR | 1 revisor humano; checklist: ¿toca `supabase/`? → pgTAP y nota de compatibilidad con la web; ¿toca SOS/offline? → prueba U nueva |
| Tag de beta | antes de repartir APK | 08 §8.2 niveles U, I, DB, S, E verdes + F con tabla |
| Candidato (Fase F) | antes de pedir aprobación | todo lo anterior + 11 sin P0 abiertos + firma real + notas de versión |

## 9.4 Acciones

| ID | Pri. | Acción | Verificación |
|---|---|---|---|
| CI-01 | P1 | Crear `.github/workflows/ayni-ci.yml` con jobs formato/analisis/test/secretos (sin Supabase al principio) | corre en PR de prueba contra la rama de trabajo; **no se hace push sin autorización** |
| CI-02 | P1 | Añadir `integracion` + `pgtap` con `supabase start` | 16/0 e 104/0 en runner |
| CI-03 | P2 | `osv-scanner` + `pub outdated` informativo | reporte en PR |
| CI-04 | P2 | Artefacto APK debug por PR para QA manual | descarga desde Actions |
