# 02 · Auditoría de seguridad (app y entorno de desarrollo)

Niveles de evidencia: **U** prueba unitaria/widget · **I** Supabase local · **E** emulador · **F** teléfono físico · **P** producción · **L** lectura de código / grep.

## 2.1 Dependencias del entorno de desarrollo (§5 del encargo)

| Punto | Estado | Evidencia |
|---|---|---|
| `localhost` / `127.0.0.1` / `10.0.2.2` en `lib/` | VERIFICADO: no hay. Único `http://` es el placeholder de `supabaseUrl` y `fromEnvironment`. | `grep -rnE 'localhost\|127\.0\.0\.1\|10\.0\.2\.2\|http://' lib` → 2 líneas en `env.dart` |
| HTTP en release | VERIFICADO (U): `permitirHttp` solo `kDebugMode`; en release `Env.validar()` rechaza URL no HTTPS (`env.dart:70-71`). Manifest sin `usesCleartextTraffic`. | `env.dart:48-60,70`; `AndroidManifest.xml` |
| Credenciales en Git | VERIFICADO: `env/*.json` ignorado; `git grep` de `sb_secret_`, `service_role`, `BEGIN .* PRIVATE KEY` → 7 coincidencias, **todas** son código que las rechaza (`env.dart:29`, `env_test.dart:24-26`, `tool/dev_local.sh`, README) | `.gitignore`, `git ls-files env/` vacío |
| Service-role en la app | VERIFICADO: la app solo recibe `SUPABASE_ANON_KEY`; `env/remoto.json` contiene solo `sb_publishable_…` | `env.dart`, 09-supabase.txt |
| Bypass de autenticación / cuentas de prueba | VERIFICADO: no hay; `signInAnonymously` es la vía normal de entrada | `auth_providers.dart` |
| Datos falsos presentados como reales | VERIFICADO PARCIALMENTE: directorio y recursos usan seed de ejemplo (`51999000001…`) — ya señalado en NOR-09/10 | `supabase/seed.sql` |
| Flags de desarrollo en código | VERIFICADO: 2 `kDebugMode` (`env.dart:50`, `main.dart`), ningún `assert` con efectos | grep |
| Registros de depuración | VERIFICADO: 0 `print(`/`debugPrint(` en `lib/` | grep |
| Certificados inseguros / pinning | Sin pinning (no exigido). Sin `trustAnchors` custom. VERIFICADO (L) | `android/app/src/main/res/` sin `network_security_config` |
| Configuraciones `development` / `staging` / `production` | PENDIENTE: hoy hay `env/emulador.json` y `env/remoto.json` como `--dart-define-from-file`. Falta `env/staging.json` y documentarlo. No requiere código. | 02-entorno-dev.txt |

## 2.2 Seguridad móvil (§12)

| Punto | Estado | Evidencia |
|---|---|---|
| Sesión | VERIFICADO (L): `supabase_flutter` guarda la sesión con `flutter_secure_storage` (Keystore / EncryptedSharedPreferences) | `main.dart`, pubspec |
| Claves SQLite | VERIFICADO (U): claves aleatorias de 32 bytes por base en `flutter_secure_storage`; `abrirBaseCifrada` falla si `PRAGMA key` no aplica (`cifrado.dart:122-147`); pruebas `cifrado_test.dart` | 06-sqlite-offline.txt |
| `allowBackup` | VERIFICADO: `android:allowBackup="false"` | `AndroidManifest.xml` |
| Componentes exportados | VERIFICADO: solo `MainActivity` exportada (LAUNCHER). Sin `intent-filter` de deep link, sin `<provider>`/`<receiver>` propios | 03-android.txt |
| `FLAG_SECURE` (capturas) | PENDIENTE (P1): no se usa. «Mi familia» muestra fotos y datos de menores → añadir en esa ruta. | grep `FLAG_SECURE`, `secureFlag` → 0 |
| Permisos del Manifest | VERIFICADO (L): declarados INTERNET, ACCESS_FINE/COARSE_LOCATION, ACCESS/CHANGE_WIFI_STATE, BLUETOOTH, BLUETOOTH_ADMIN, BLUETOOTH_ADVERTISE/CONNECT/SCAN, NEARBY_WIFI_DEVICES (`AndroidManifest.xml:3-20`). Los plugins añaden por merge ACCESS_NETWORK_STATE (connectivity_plus). **No** hay BACKGROUND_LOCATION, READ_CONTACTS, RECORD_AUDIO, CAMERA, SMS ni CALL_PHONE. Justificación en 05-auditoria-mobile.md | 07-nearby-permisos.txt |
| Logs con datos sensibles | VERIFICADO (L): sin logging a red; errores se traducen (`textoDeError`) | — |
| Validación de entradas | VERIFICADO (U+I): `publicar_validado.sql` rechaza coordenadas fuera de Perú, texto > límites, categoría inválida; pruebas pgTAP 104 aserciones | 09-supabase.txt |
| Cierre de sesión | VERIFICADO PARCIALMENTE: `cerrarSesion` solo hace `signOut` (`auth_repository.dart:90`); pide confirmación pero **no avisa si hay operaciones pendientes** y no las reasigna ni las borra (ver 04 §P0-4) | `perfil_screen.dart:17-50`, `auth_providers.dart:53-57` |
| Dependencias vulnerables | VERIFICADO PARCIALMENTE: `flutter pub outdated` muestra actualizaciones menores; ninguna con aviso de seguridad conocido hoy. Sin herramienta automática (ver 09-ci-cd) | `pr_test.err` |
| Root detection / bloqueos | **No implementar** (decisión): perjudica accesibilidad y no reduce el riesgo real (datos ya cifrados, sin pago) | — |
| `minifyEnabled` / `shrinkResources` | VERIFICADO PARCIALMENTE: no se configuran explícitamente; se confía en el R8 por defecto del plugin de Flutter en release. No hay `proguard-rules.pro` propio (no hace falta hasta hoy: sin reflexión ni serialización por nombre) | `build.gradle.kts:61-69` |

## 2.3 Firma de publicación

| Punto | Estado | Evidencia |
|---|---|---|
| Keystore fuera del repo | VERIFICADO: `~/.config/ayni/release/` (keystore + `key.properties`), leídos desde `build.gradle.kts`; `android/key.properties` ignorado | `ls -la ~/.config/ayni/release/`, `.gitignore` |
| Fallback a debug | VERIFICADO (L+E): sin `key.properties` el release queda sin firmar (`signingConfig = null` → el build falla). Solo con la variable explícita `AYNI_FIRMA_DEBUG=1` firma con debug («nunca para distribuir»). El `app-release.apk` actual está firmado con la clave de publicación: `apksigner verify --print-certs` → `CN=Ayni, OU=Ayni App, O=Ayni, L=Lima, C=PE` | `build.gradle.kts:21-30,61-67`; `~/.config/ayni/release/ayni-release.jks` (600) |
| Copia de seguridad del keystore | PENDIENTE: no documentada. Si se pierde, no se puede actualizar la app publicada. | — |
| Google Play App Signing | PENDIENTE (decisión al publicar) | — |

## 2.4 Hallazgos y acciones

| ID | Severidad | Hallazgo | Acción | Prueba |
|---|---|---|---|---|
| SEC-01 | P1 | «Mi familia» sin `FLAG_SECURE` | Añadir `FLAG_SECURE` solo en rutas `/familia/*` vía canal nativo (o paquete `secure_application`); desactivar al salir | widget test de la ruta + prueba manual E/F con captura |
| SEC-02 | P1 | Sin `env/staging.json` ni doc de entornos | Añadir plantilla `env/*.json.example` (sin claves) + sección en README | `flutter build apk --dart-define-from-file=env/staging.json` compila |
| SEC-03 | P1 | Keystore sin copia ni procedimiento | Documentar en `10-plan-lanzamiento.md`; cifrar copia (age/gpg) fuera del PC | checklist |
| SEC-04 | P2 | Sin escaneo automático de secretos ni de dependencias | gitleaks + `flutter pub outdated` en CI (09) | pipeline verde |
| SEC-05 | P2 | iOS: `Info.plist` sin `NS*UsageDescription` (0) | Fuera de alcance Android; si se compila iOS, añadir textos de ubicación, Bluetooth, red local, cámara, fotos | compilación iOS |

No se encontró ninguna vulnerabilidad **P0** en la app.
