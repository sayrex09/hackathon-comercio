# ayni_app — Ayni 2.0 (Flutter)

App móvil de Ayni. La PWA de `main` sigue siendo la versión de presentación;
esta app vive en la rama `flutter/ayni-2.0` y reutiliza `../supabase/`
(migraciones, seed, config) sin duplicarlo.

- Identificador provisional: `pe.ayni.app` (Android `applicationId`/`namespace`, iOS bundle id).
  **Verificar disponibilidad antes de publicar.**
- Plataformas: Android (verificada). iOS: carpeta generada, **no compilada** (requiere macOS + Xcode).

## Entorno (verificado 2026-11-07)

| Pieza | Versión / ruta |
|---|---|
| Flutter | 3.47.9 stable (Dart 3.13.7), `~/development/flutter`, SHA-256 del tarball verificado |
| Android SDK | `~/development/android-sdk` (propio; no toca `~/Android/Sdk`): cmdline-tools 16111833 (SHA-1 verificado), platform-tools 37.0.1, android-36, build-tools 36.0.0, NDK 28.2.13676358 |
| JDK | OpenJDK 21 del sistema (`flutter config --jdk-dir`) |
| `flutter doctor` | Android toolchain ✓, licencias ✓. Avisos: Flutter fuera del PATH (intencional) y sin dispositivo conectado |

```bash
source ~/development/ayni-env.sh   # exporta FLUTTER_ROOT, ANDROID_HOME, JAVA_HOME y PATH solo en esta shell
cd ayni_app
flutter pub get
flutter analyze && flutter test
flutter build apk --debug
```

## Estructura (se completa por fases, ver `../docs/ayni-2.0/01-auditoria-y-matriz.md` §7)

```text
lib/
  app/        tema (verde / rojo), router, providers
  core/       database, sync, network, location, nearby, mesh   (fases 3–7)
  features/   auth, community, emergency, sos, family, ...       (fases 2–5)
  shared/     widgets, models, utils
```

Las carpetas se crean cuando hay código real que ponerles; no hay stubs vacíos.
