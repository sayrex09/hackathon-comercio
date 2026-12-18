# flutter_tts 4.2.5 — copia local (vendored)

- Origen: https://pub.dev/packages/flutter_tts versión **4.2.5** (MIT, © 2018 Daniel Lutton; ver `LICENSE`).
- Motivo: la 4.2.5 aplica el Kotlin Gradle Plugin (`kotlin-android`), incompatible con
  Built-in Kotlin de AGP 9 (issues upstream #636, #644–#647; PRs #643/#656/#660 sin fusionar).
- Único archivo modificado: `android/build.gradle`
  - quitado `classpath kotlin-gradle-plugin`, `apply plugin: 'kotlin-android'` y `kotlin-stdlib`;
  - `kotlinOptions { jvmTarget }` → `kotlin { compilerOptions { jvmTarget = JVM_11 } }`.
- Sin cambios: `lib/` (API Dart), `ios/`, `macos/`, `windows/`, código Kotlin de `android/src/`.
- Omitidos de la copia: `example/`, `test/`, `gen/`, `CODE_OF_CONDUCT.md`.

Comprobar que sigue siendo igual al original salvo el build.gradle:

```bash
diff -rq ~/.pub-cache/hosted/pub.dev/flutter_tts-4.2.5 third_party/flutter_tts
```

**Salida de la copia:** cuando pub.dev publique una versión sin KGP, cambiar en
`pubspec.yaml` a `flutter_tts: ^<versión>`, borrar `third_party/flutter_tts` y repetir
`flutter analyze`, `flutter test`, `flutter build apk --debug` y un build de iOS en macOS.
