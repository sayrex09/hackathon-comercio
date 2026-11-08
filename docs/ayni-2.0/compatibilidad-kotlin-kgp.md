# Compatibilidad Kotlin Gradle Plugin (KGP) / Built-in Kotlin — `flutter_tts`

Fecha del análisis: 2026-11-07 · Rama: `flutter/ayni-2.0` (HEAD `08bf85b`)

## Estado: advertencia conocida, sin cambios en dependencias

`flutter build apk` emite:

```
WARNING: Your app uses the following plugins that apply Kotlin Gradle Plugin (KGP): flutter_tts
Future versions of Flutter will fail to build if your app uses plugins that apply KGP.
```

El build **compila** (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`). Es una
advertencia de futuro, no un error actual.

## Versiones

| Componente | Versión | Fuente |
|---|---|---|
| Flutter | 3.47.9 (stable, `c197ca5199`) | `flutter --version` |
| Dart | 3.13.7 | `flutter --version` |
| Android Gradle Plugin | 9.1.0 | `android/settings.gradle.kts` |
| Gradle | 9.3.1 | `android/gradle/wrapper/gradle-wrapper.properties` |
| Kotlin (KGP en classpath raíz) | 2.4.0 (`apply false`) | `android/settings.gradle.kts` |
| `android.builtInKotlin` | `false` | `android/gradle.properties` |
| `flutter_tts` | 4.2.5 (última en pub.dev, publicada 2026-01-05) | `pubspec.lock`, API de pub.dev |

## Causa raíz

1. AGP 9 trae Kotlin integrado (*Built-in Kotlin*) y, por defecto, prohíbe que un
   módulo aplique `org.jetbrains.kotlin.android`.
2. El proyecto fija `android.builtInKotlin=false`. Con ese valor, el Flutter Gradle
   Plugin aplica `kotlin-android` a los subproyectos (`FlutterPluginUtils.detectApplyingKotlinGradlePlugin`)
   y escanea los `build.gradle` de cada plugin buscando declaraciones de KGP.
3. `flutter_tts-4.2.5/android/build.gradle` contiene `apply plugin: 'kotlin-android'`,
   `kotlinOptions {}` y `kotlin-gradle-plugin` en su `buildscript`. Es el **único**
   plugin que Flutter reporta. La app (`android/app/build.gradle.kts`) no aplica KGP.
4. Con AGP ≥ 9, Flutter imprime la advertencia.

### Prueba: activar Built-in Kotlin hoy rompe el build

`flutter build apk --debug -Pandroid.builtInKotlin=true`, con `flutter_tts` 4.2.5 → **FAILED**:

```
Failed to apply plugin 'org.jetbrains.kotlin.android'.
The 'org.jetbrains.kotlin.android' plugin is no longer required for Kotlin support since AGP 9.0.
Solution: Remove the 'org.jetbrains.kotlin.android' plugin from ... flutter_tts-4.2.5/android/build.gradle
```

Por eso `android.builtInKotlin` **sigue en `false`**.

## ¿Existe una versión compatible de `flutter_tts`?

**No, al 2026-11-07.**

- pub.dev: la última versión es 4.2.5. No hay prereleases.
- El repositorio `dlutton/flutter_tts` no recibe pushes desde el 2026-01-05.
- Issues abiertos sobre el tema: #636, #644, #645, #646 y #647.
- PRs abiertos, ninguno fusionado:
  - #643: un solo archivo.
  - #656: 5 archivos.
  - #660: 16 archivos, actualizado el 2026-11-06.
- En #646 un comentario advierte que conviene planificar como si la migración no
  llegara upstream a tiempo.

Por eso **no se actualizó la dependencia**: no existe una versión compatible y estable.

Alternativas revisadas en pub.dev:

- `text_to_speech` 0.2.3 (2021) y `flutter_tts_improved` 1.0.3 (2019): abandonados, se descartan.

## Validación: `flutter_tts` es el único bloqueo

Hice la prueba en un *git worktree* temporal, ya eliminado. No toqué el repo ni la caché de Pub.

- Copia de `flutter_tts` 4.2.5 con el parche de abajo, vía `dependency_overrides: path:`.
- `android.builtInKotlin=true`.

Resultados:

- `flutter build apk --debug` → `✓ Built`, sin advertencia KGP ni errores de Kotlin.
- `FlutterTtsPlugin` está en `classes7.dex`/`classes13.dex` y en `GeneratedPluginRegistrant`.

Los únicos avisos restantes son de `javac` (opciones `source/target 8` y APIs deprecadas
en `nearby_connections` 4.3.0, plugin Java). No tienen relación con KGP.

**No verificado:** que la voz suene en un dispositivo con el plugin parcheado. La
prueba solo cubrió la compilación.

### Parche mínimo validado (`android/build.gradle` de flutter_tts)

```diff
     dependencies {
         classpath 'com.android.tools.build:gradle:8.13.0'
-        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
     }
 ...
 apply plugin: 'com.android.library'
-apply plugin: 'kotlin-android'
 ...
         targetCompatibility = JavaVersion.VERSION_11
     }
+}
 
-    kotlinOptions {
-        jvmTarget = JavaVersion.VERSION_11
+kotlin {
+    compilerOptions {
+        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11
     }
 }
-dependencies {
-    implementation "org.jetbrains.kotlin:kotlin-stdlib:$kotlin_version"
-}
```

`kotlin-stdlib` lo agrega Built-in Kotlin. Este parche **solo** sirve con AGP ≥ 9 y
Built-in Kotlin activo.

## Plan de migración (sin romper la app)

El TTS ya está aislado detrás de `Lector` (`lib/core/accesibilidad/voz_y_enlaces.dart`).
Lo usan `lectorProvider` y los tests con dobles. Cualquier opción cambia solo `LectorTts`
o la dependencia; no toca pantallas, SQLite, Supabase ni emergencias.

| Opción | Cuándo | Riesgo |
|---|---|---|
| **A. Esperar upstream** (recomendada ahora) | Hasta que pub.dev publique una versión que no aplique KGP. Entonces se sube la versión y se cambia `android.builtInKotlin=true`. | Ninguno hoy: el build funciona. |
| B. Fork fijado | Si Flutter convierte la advertencia en error antes de que haya release: usar `dependency_overrides` con `git:` a un fork propio, fijado por commit, con el parche de arriba. | Mantener el fork. No usar ramas de PR ajenas sin fijar el commit. |
| C. TTS propio por *platform channel* | Si el plugin se abandona del todo: ~60 líneas de Kotlin en `MainActivity` (`android.speech.tts.TextToSpeech`) más `LectorTts` sobre `MethodChannel`. Compila nativo con Built-in Kotlin. | Implementar y probar en el dispositivo. Solo Android (la app ya es solo Android). |

Antes de activar `android.builtInKotlin=true`:

1. `flutter build apk --debug` no debe reportar plugins con KGP.
2. Revisar el bloque `kotlin { compilerOptions { jvmTarget } }` de
   `android/app/build.gradle.kts`. Con Built-in Kotlin compiló en la prueba.
3. Quitar `id("org.jetbrains.kotlin.android") version "2.4.0" apply false` de
   `settings.gradle.kts` solo cuando ningún subproyecto lo necesite.
4. Ejecutar `flutter analyze`, `flutter test` y `flutter build apk --debug`, y probar
   el botón «Oír» en un dispositivo físico.
