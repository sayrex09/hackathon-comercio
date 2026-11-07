# Firma de publicación Android (`pe.ayni.app`)

> Paso 7.2 de Ayni 2.0. Este documento **no contiene secretos**: solo rutas,
> procedimientos y la huella pública del certificado.

## Qué existe y dónde

| Elemento | Ubicación | Permisos | ¿En Git? |
|---|---|---|---|
| Keystore de publicación | `~/.config/ayni/release/ayni-release.jks` (máquina de quien publica) | `600`, carpeta `700` | **No** |
| Contraseñas + alias | `~/.config/ayni/release/key.properties` | `600` | **No** |
| Configuración de Gradle | `ayni_app/android/app/build.gradle.kts` | — | Sí (sin secretos) |

- Tipo PKCS12, alias `ayni-release`, RSA 4096, validez 10 000 días (hasta 2054).
- Titular: `CN=Ayni, OU=Ayni App, O=Ayni, L=Lima, C=PE`.
- **Huella SHA-256 del certificado** (pública; sirve para comprobar que un APK
  es nuestro):
  `C9:BE:E9:11:3E:D7:71:49:FD:E0:50:61:73:4C:69:9A:E0:EB:C0:9B:65:F3:3C:05:CC:A2:1B:81:95:B0:21:4C`
- La contraseña se generó al azar (`secrets.token_urlsafe(32)`), se pasó a
  `keytool` por variable de entorno y **nunca se imprimió** ni se escribió en
  otro lugar que `key.properties`. En PKCS12 la contraseña del almacén y la de
  la clave son la misma.
- `.gitignore` de `android/` ya excluye `key.properties`, `*.jks` y `*.keystore`.

## Cómo lo usa Gradle

`build.gradle.kts` lee `~/.config/ayni/release/key.properties` (o la ruta de la
variable `AYNI_KEY_PROPERTIES`). Comportamiento:

| Situación | Resultado de `flutter build apk --release` |
|---|---|
| Existe `key.properties` | Firma con la clave de publicación |
| No existe y `AYNI_FIRMA_DEBUG=1` | Firma con la clave de **debug** (solo pruebas locales; no distribuir) |
| No existe y sin la variable | **Falla** con un mensaje explicativo (nunca un release sin firma) |

Por eso el resto del equipo puede seguir usando `flutter run` / builds debug
sin tener el keystore.

## Verificar la firma de un APK

```bash
~/development/android-sdk/build-tools/36.0.0/apksigner verify --verbose --print-certs \
  build/app/outputs/flutter-apk/app-release.apk
```

Debe decir `Verified using v2 scheme (APK Signature Scheme v2): true` y el
`certificate SHA-256 digest` debe coincidir con la huella de arriba (en
minúsculas y sin `:`).

## Respaldo (obligatorio antes de publicar)

**Si se pierde el keystore o su contraseña, no se puede volver a publicar una
actualización de `pe.ayni.app`**: los teléfonos rechazan un APK con otra firma
y habría que publicar otra app con otro identificador (los usuarios perderían
sus datos locales al reinstalar). Si se filtra, cualquiera puede publicar una
actualización falsa que los teléfonos aceptarían.

Procedimiento recomendado (lo hace **una** persona responsable):

1. Guardar la contraseña (`storePassword` de `key.properties`) en el gestor de
   contraseñas del equipo (Bitwarden/1Password/KeePassXC), en una entrada
   «Ayni — keystore release», compartida solo con 2 personas.
2. Crear una copia cifrada del keystore con una frase **distinta** a la del
   keystore:
   ```bash
   cd ~/.config/ayni/release
   tar czf - ayni-release.jks key.properties \
     | gpg --symmetric --cipher-algo AES256 -o ~/ayni-release-respaldo.tar.gz.gpg
   sha256sum ~/ayni-release-respaldo.tar.gz.gpg
   ```
   Guardar esa frase en el gestor de contraseñas, en otra entrada.
3. Copiar `ayni-release-respaldo.tar.gz.gpg` a **dos** lugares independientes
   (p. ej. USB guardada fuera de casa + almacenamiento en la nube personal).
   El archivo está cifrado; sin la frase no sirve.
4. Probar la restauración en otra carpeta y comparar la huella:
   ```bash
   mkdir -p /tmp/prueba && gpg -d ~/ayni-release-respaldo.tar.gz.gpg | tar xzf - -C /tmp/prueba
   keytool -list -v -keystore /tmp/prueba/ayni-release.jks | grep SHA256
   rm -rf /tmp/prueba
   ```
5. Borrar copias intermedias en claro. **Nunca** enviar el `.jks` ni
   `key.properties` por chat, correo, issue o commit.

### Si se publica en Google Play

Activar *Play App Signing*: Google guarda la clave de la app y la nuestra pasa
a ser la **clave de subida** (si se pierde, Google permite reemplazarla). Sigue
siendo obligatorio el respaldo anterior.

### Si se sospecha una filtración

Sin Play App Signing no hay rotación posible para los APK ya instalados:
avisar al equipo, dejar de distribuir y evaluar publicar con una clave nueva
(APK Signature Scheme v3 permite rotación con *proof-of-rotation* usando
`apksigner rotate`, pero requiere la clave antigua).

## Estado

- [x] Keystore generado fuera del repo con permisos `600`.
- [x] Gradle firma el release con él y falla si falta.
- [x] Firma del APK release verificada con `apksigner` (ver informe del paso 7).
- [ ] **Ejecución funcional del release: PENDIENTE.** El release exige un
  `SUPABASE_URL` con `https`. Con `env/emulador.json` (`http://10.0.2.2`),
  la APK firmada se instala y arranca, pero solo muestra «Configuración
  inválida: En release SUPABASE_URL debe usar https». Esta protección es
  intencional. Las pruebas funcionales en emulador se hacen con builds
  debug. Para probar el release hace falta un Supabase con https; el
  remoto no se usa para pruebas.
- [ ] **Pendiente (humano):** respaldo cifrado en dos ubicaciones y contraseña
      en el gestor del equipo. El agente no puede hacerlo por ustedes.
