# ayni_app — Ayni 2.0 (Flutter, Rediseño v4)

App móvil nativa de Ayni para Android. Se trabaja en la rama `ayni-v4`, que
integra el Rediseño v4 de `flutter/ayni-2.0`. Reutiliza `../supabase/`
(migraciones, seed y config) sin duplicarlo.

Las funciones, el estado de las pruebas y lo que falta verificar están en el
[README raíz](../README.md). El plan del rediseño está en
[`../IMPLEMENTATION_PLAN.md`](../IMPLEMENTATION_PLAN.md).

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
flutter analyze && flutter test     # unitarios + widgets, sin red (repositorio falso)
```

## Configuración de Supabase (paso 4)

La app recibe URL y clave por `--dart-define-from-file`. Los `env/*.json` están
en `.gitignore`, salvo `env/example.json`.

- **Solo la clave pública** (anon/publishable). La `service_role` nunca va en la app.
- `main.dart` valida la configuración al arrancar. Si falla, muestra
  "Configuración inválida" y **no** se conecta.
- **Release exige https.** Http solo se admite en debug, y solo hacia
  `10.0.2.2`/`127.0.0.1`/`localhost`. Lo controla
  `android/app/src/debug/res/xml/network_security_config.xml`, que no entra en el APK release.

```bash
# env/local.json    -> {"SUPABASE_URL":"http://127.0.0.1:54321","SUPABASE_ANON_KEY":"..."}
# env/emulador.json -> igual, con http://10.0.2.2:54321
# env/network.json  -> igual, con la IP LAN del PC (actualmente 10.131.48.37)
flutter run --dart-define-from-file=env/emulador.json

# Teléfono físico en la misma red Wi-Fi que el PC:
flutter run --dart-define-from-file=env/network.json

# Integración real contra Supabase LOCAL (se salta si la URL no es local)
flutter test --tags supabase-local --dart-define-from-file=env/local.json
tool/limpiar_prueba_local.sh        # borra exactamente los usuarios creados por esa prueba
```

### Auth y navegación

- **Sesión anónima automática**, igual que la PWA.
- **Verificar cuenta:** `updateUser` con correo y clave. Conserva el mismo id, así
  que las publicaciones siguen siendo del usuario. El trigger de `perfiles` marca `verificado`.
- **Ingresar:** inicio de sesión con correo y clave.
- **Cerrar sesión:** después vuelve a crear una sesión anónima.
- **Perfil propio:** se lee con la RPC `mi_perfil`, la misma de la migración de seguridad.
  La app nunca lee `perfiles.telefono` ni la ubicación de otros usuarios.
- **Navegación (v4):** go_router con `StatefulShellRoute` y 4 pestañas: Inicio (`/`),
  Mapa, Publicar y Perfil. Primer uso: `/bienvenida → /tutorial → /consentimiento →
  /permiso-ubicacion`. Cuenta: `/cuenta/verificar` y `/cuenta/ingresar`. SOS (`/sos/...`),
  Servicios, Favores, emergencia (`/emergencia/...`), moderación, Mi familia (`/familia/...`),
  red cercana (`/cerca`) y Ayuda se abren desde Inicio o Perfil (ver `lib/app/router.dart`).

### Estado verificado (2026-11-07, histórico; el actual está en el README raíz)

| Prueba | Resultado |
|---|---|
| `flutter analyze` | sin issues |
| `flutter test` | 10 OK, 3 omitidas (las de integración, sin `--tags`) |
| `flutter test --tags supabase-local` (Supabase local real) | 3/3 OK: flujo anónimo → verificar → login; credenciales erróneas; **un cliente no puede hacerse moderador ni leer `telefono`/`ubicacion` de `perfiles`** |
| Emulador `ayni_api36` (API 36, debug) | crea un anónimo; al reiniciar la app reutiliza la sesión (0 usuarios nuevos); "Verificar" deja el mismo id con `verificado=t`; "Cerrar sesión" crea un anónimo nuevo |
| APK release con URL http | muestra "Configuración inválida"; 0 usuarios creados en el servidor |

**Sin verificar:**
- Dispositivo físico.
- iOS.
- Supabase remoto: no está vinculado y no se ha tocado.
- Login con Google y OTP. La PWA los tiene; aquí aún no están implementados.

Emulador propio (en `~/development/avd`, no toca `~/.android/avd`):

```bash
ANDROID_AVD_HOME=~/development/avd $ANDROID_HOME/emulator/emulator -avd ayni_api36
```

## Almacenamiento local cifrado y sincronización (paso 5)

Detalle y resultados: [`../docs/ayni-2.0/02-sqlite-y-sync.md`](../docs/ayni-2.0/02-sqlite-y-sync.md).

- **Base principal:** `files/ayni.db`. Contiene la caché de la comunidad y la cola offline.
- **"Mi familia":** `files/familia.db`. Usa otra clave y **nunca** se sincroniza.
- **Cifrado:** ambas bases usan SQLite3MultipleCiphers, con la clave en Keystore/Keychain. Si el motor no cifra, la app no abre la base.
- **SQLite** no guarda contraseñas, tokens ni claves de Supabase. La sesión la gestiona supabase_flutter y hay un test que lo comprueba.

```bash
flutter test                                    # 2026-11-08: 414 OK, 16 omitidas, 18 fallidas (perfil_test, ver README raíz)
flutter test --tags supabase-local --dart-define-from-file=env/local.json \
  test/integration/sync_supabase_local_test.dart   # 5/5 contra Supabase LOCAL
bash tool/limpiar_prueba_local.sh               # borra los usuarios de prueba

# Con el emulador arrancado:
tool/verificar_persistencia_android.sh          # Keystore + cifrado tras reinicio
flutter build apk --debug --dart-define-from-file=env/emulador.json
adb install -r build/app/outputs/flutter-apk/app-debug.apk
python3 tool/e2e_sync_emulador.py               # modo avión, reinicio, reconexión, sin duplicados
```

Tras cambiar las tablas, regenera el código con `dart run build_runner build`.

## Estructura

```text
lib/
  app/        tokens v4 (color, espacio, radio, Figtree), tema único, router, shell de 4 pestañas
  core/       accesibilidad (TTS), config, db (Drift + cifrado), location, modos,
              nearby (+ mesh deshabilitado), supabase (sesión), sync (cola offline + SyncEngine)
  features/   auth, ayuda, busqueda, community (servicios, favores, publicar), emergencia (SOS,
              tablero, recursos, directorio, cerca), familia, mapa, moderacion, onboarding
  shared/     widgets Ayni* del sistema de diseño v4; ui/ (componentes previos, en retiro)
assets/       fonts/ (Figtree, OFL), icons/ (38 SVG), images/ (logo)
third_party/  flutter_tts (copia local del plugin, ver VENDORED.md)
tool/         dev_local.sh, prueba_fisica_nearby.sh, e2e_sync_emulador.py, scripts de verificación
```

Las carpetas se crean cuando hay código real que ponerles; no hay stubs vacíos.
