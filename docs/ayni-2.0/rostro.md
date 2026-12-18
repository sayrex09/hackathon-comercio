# Reconocimiento facial (Etapa 8B)

Porta a Flutter el reconocimiento facial de la rama `happyface` (PWA con
`@vladmandic/face-api` 1.7.15). Las pantallas siguen la fila «Reconocimiento
facial» del flujo 8 en Figma `ayni2` › Rediseño v4, y el flujo «8b ·
Reconocimiento facial» de la página «Flujos actuales de la app».

Lo pidió el usuario el 2026-11-08, lo que deja sin efecto la decisión D2
(«Etapa 8B fuera de alcance»).

## Qué hace

| Pantalla | Ruta | Qué pasa |
|---|---|---|
| Activar | (antes de cualquiera de las de abajo) | Viene apagado. Se enciende con una casilla de consentimiento que incluye a los menores (madre, padre o tutor). |
| Registrar su rostro | `/familia/:id/rostro` | 3 fotos seguidas con la cámara frontal. Exige una sola cara, de frente y cerca, y que las 3 se parezcan entre sí. |
| ¿Es de mi familia? | `/familia/reconocer` | Una foto. La compara con los rostros guardados y muestra al más parecido si queda bajo el umbral. |
| Mi rostro | `/perfil/rostro` | Registrar, verificar («Eres tú.») o borrar el rostro propio. Desactivar borra todos los rostros. |

También cambian la lista de Mi familia («con rostro» o «sin rostro» y la fila
«¿Es de mi familia?»), la ficha (fila del rostro y «Registrar» o «Borrar su
rostro»), el formulario «Agregar familiar» (fila «Registrar su rostro
(opcional)») y Perfil (fila «Mi rostro»).

## Privacidad

- **Nunca se guarda la foto.** La cámara la escribe en la caché de la app, el
  motor la lee y `fotografiarYAnalizar` la borra en un `finally`, aunque falle
  el análisis.
- **Solo números.** Cada muestra es un vector de 128 `float32` (512 bytes)
  dentro de la base cifrada de Mi familia (`familia.db`, SQLite3MC), en las
  tablas `muestras_rostro` y `ajustes_rostro` (esquema v4).
- **No sale del teléfono.** Mi familia no se sincroniza ni sale por Red
  cercana. `familia_aislamiento_test.dart` comprueba que fuera de
  `features/familia` solo el enrutador y Perfil importan el módulo de rostro,
  y que nada de `features/busqueda` (lo único que publica) llega a las
  muestras. «Se perdió» sigue sin enviar foto ni rostro.
- **Borrado.** Eliminar a un familiar borra sus muestras (borrado explícito y
  además `ON DELETE CASCADE`). «Desactivar» borra todas las muestras y el
  consentimiento. «Borrar todo» de Mi familia destruye la base y su clave.
- **Cámara solo en primer plano.** Se apaga al salir de la pantalla y cuando
  la app pasa a segundo plano.

## Cómo funciona

```
cámara frontal (paquete camera) → JPEG en caché
  → RostroCanal.kt (MethodChannel pe.ayni.app/rostro, un hilo propio)
      ML Kit face-detection 16.1.7 (modelo incluido en el APK, sin red)
        → caras, ancho, giro, ojos y boca (contornos)
      recorte alineado como face-api (useDlibAlignment)
      LiteRT 1.4.2 → 128 números
  → Dart: validación, distancia euclidiana, umbral 0,6
```

### Recorte

Es el mismo que hace face-api con `useDlibAlignment: true`, que es lo que usa
happyface:

- `ref` = centro de los dos ojos y la boca.
- `lado` = ⌊distancia media ojo→boca / 0,45⌋.
- `x` = ⌊máx(0, ref.x − 0,5·lado)⌋ e `y` = ⌊máx(0, ref.y − 0,43·lado)⌋.
- Se recorta al borde de la foto, se completa a un cuadrado con negro centrado
  y se escala a 150×150.

Los puntos salen de ML Kit (centros de los contornos de ojos y labios) y no
del detector de 68 puntos de face-api, así que el recorte no es idéntico al de
happyface.

### Modelo

`ayni_app/assets/models/rostro_dlib_128.tflite` (5,68 MB, cuantización
dinámica) es la red ResNet-29 de reconocimiento facial de dlib que trae
face-api (`face_recognition_model`), convertida a TFLite con
`tool/rostro/convertir_rostro.py`. La entrada es `[1,150,150,3]` RGB 0..255;
la normalización va dentro del modelo.

**Licencias:** Davis King liberó el modelo de dlib al dominio público.
face-api.js y el fork `@vladmandic/face-api` son MIT. ML Kit se rige por los
términos de Google ML Kit. LiteRT es Apache 2.0.

**Versión:** cada muestra guarda `modelo = dlib-faceapi-128-v1`. Si cambia el
modelo, las muestras viejas se ignoran y hay que registrar de nuevo.

### Verificación de la conversión

Hecha el 2026-11-08 con `tool/rostro/{preparar_entradas.py,referencia_faceapi.js,comparar.py}`
sobre 6 retratos de dominio público (Biden ×2, Harris ×2, Obama, Trump), que no
están en el repositorio. Las entradas son las mismas que da face-api.

| Comparación | Error máximo |
|---|---|
| Red en TensorFlow vs face-api 1.7.15 (wasm) | 0,00032 por componente |
| TFLite float32 vs face-api | 0,0013 de distancia |
| TFLite float16 vs face-api | 0,0016 de distancia |
| TFLite dinámico (el que se usa) vs face-api | 0,028 de distancia por vector; 0,006 en distancias entre pares |

Con face-api, la misma persona queda a 0,27–0,31 y personas distintas a
0,616–0,90.

### En el emulador

`tool/rostro/verificar_rostro_android.sh <carpeta_fotos>` corre
`integration_test/rostro_dispositivo_test.dart` con ML Kit y LiteRT reales, y
`tool/rostro/comparar_dispositivo.py` compara con face-api.

Resultado del 2026-11-08 en el emulador Pixel 9 Pro (x86_64), con las mismas 6
fotos, en debug y en release (R8), con resultados idénticos:

- Las 6 fotos dan una sola cara y un vector válido. Preparar el motor tarda
  ~0,2 s (2,4 s la primera vez tras instalar), y cada foto entre 0,45 y
  1,3 s.
- Los ojos y la boca de ML Kit quedan a 3–4 px de los de face-api, en recortes
  de 220–370 px. Los vectores quedan a 0,08–0,14 de los de face-api.
- Las distancias entre pares difieren como mucho 0,04 de las de face-api. La
  misma persona queda a 0,30–0,31 (face-api: 0,27–0,31).
- **Un falso positivo:** con face-api, Biden y Trump quedaban a 0,616 y 0,618,
  justo encima del umbral. En el celular quedan a 0,580 y 0,600, por debajo, y
  «¿Es de mi familia?» mostraría «Se parece… Parecido: medio».

Para que ML Kit arranque en release hace falta la regla de
`android/app/proguard-rules.pro`. Sin ella, R8 borra los constructores de sus
registros de componentes y la detección no se inicia. La prueba en debug no lo
detecta.

## Límites

- **No detecta vida.** Una foto de una foto pasa. La pantalla lo dice: «Es una
  ayuda, no una prueba».
- **Umbral sin calibrar.** 0,6 es el de dlib y happyface. En el celular, dos
  personas distintas de las fotos de prueba quedaron a 0,580 (falso positivo,
  ver arriba). Bajarlo a 0,55 separaría estas 6 fotos, pero sería ajustarlo a
  4 adultos. Hay que calibrarlo con fotos reales de la población usuaria,
  sobre todo de niños y adultos mayores, antes de confiar en él. Entre 0,45 y
  0,6 la pantalla ya dice «Parecido: medio» con una barra ámbar.
- **Mi rostro no autentica.** No sirve para entrar a la cuenta ni para dar
  vistos buenos.
- **Sin detección en vivo.** El óvalo es una guía: la cara se analiza al
  tomar cada foto, no en cada cuadro de la vista previa.
- **Solo Android.** En iOS o en web el motor responde «no disponible» y Mi
  familia sigue funcionando sin rostro.
- **Peso.** El APK release arm64 pasa de ~19,3 a 41,8 MB, unos 22,5 MB más:
  ML Kit (8,5 MB de biblioteca y 3,8 MB de modelos), LiteRT (4,5 MB) y el
  modelo (5,7 MB). La versión de ML Kit que se descarga con Google Play
  services ahorraría ~12 MB, pero exige Play services y red la primera vez, y
  la app debe funcionar sin red.
- **Revisión legal pendiente.** Son datos biométricos, también de menores.
  El consentimiento está en `versionConsentimientoRostro`: si cambia el texto,
  hay que subir la versión.

## Archivos

| Capa | Archivos |
|---|---|
| Nativo | `android/app/src/main/kotlin/pe/ayni/app/RostroCanal.kt`, `MainActivity.kt`, dependencias en `android/app/build.gradle.kts`, `android/app/proguard-rules.pro`, permiso `CAMERA` en el manifiesto |
| Dominio | `lib/features/familia/rostro/domain/{vector_facial,analisis_rostro}.dart` |
| Datos | `lib/features/familia/rostro/data/{rostros_repositorio,motor_rostro,camara_rostro}.dart`, tablas en `familia_database.dart` (v4) |
| Aplicación | `lib/features/familia/rostro/application/{rostro_providers,captura_rostro}.dart` |
| Pantallas | `lib/features/familia/rostro/presentation/*.dart` |
| Pruebas | `test/familia/rostro_test.dart`, `test/ui/rostro_ui_test.dart`, `test/helpers/rostro_falso.dart`, `integration_test/rostro_dispositivo_test.dart` |
| Herramientas | `tool/rostro/` |

## Diferencias con Figma

- El estado «Rostro detectado» aparece después de la primera muestra
  aceptada, no en vivo (no hay detección en vivo).
- «No es él» dice «No es esa persona» y vuelve a la cámara.
- Mi rostro ya registrado también muestra «Desactivar y borrar todos los
  rostros», no solo cuando falta registrarlo.
- En «Agregar familiar», la fila «Registrar su rostro (opcional)» primero
  guarda al familiar y después abre el registro, porque el rostro necesita
  un familiar ya guardado. Al terminar se vuelve a Mi familia. Al editar a
  alguien, la fila solo aparece si aún no tiene rostro.
- La ficha dice «para que los vecinos ayuden a buscar a Lucía» en lugar de
  «buscarlo» o «buscarla»: así no hay que adivinar el género.
