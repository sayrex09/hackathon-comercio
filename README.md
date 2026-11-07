# Ayni — aplicación nativa para Android

Ayni es una aplicación móvil vecinal nativa desarrollada con Flutter para Android.
La aplicación principal vive en [`ayni_app/`](ayni_app/). El backend local de Supabase
se conserva en [`supabase/`](supabase/).

## Ejecutar en Android

Requisitos: Flutter 3.47.9, Android SDK, JDK 21 y un emulador o dispositivo Android.

```bash
source ~/development/ayni-env.sh
cd ayni_app
flutter pub get
flutter run --dart-define-from-file=env/emulador.json
```

Para revisar dispositivos disponibles:

```bash
flutter devices
```

Para ejecutar las pruebas:

```bash
cd ayni_app
flutter analyze
flutter test
```

La configuración local se entrega mediante `--dart-define-from-file`; usa
[`ayni_app/env/example.json`](ayni_app/env/example.json) como plantilla. Nunca incluyas
una clave `service_role` en la aplicación.

## Estructura

```text
ayni_app/   aplicación Flutter nativa y proyecto Android
supabase/   migraciones, configuración y seed local compartidos
docs/       documentación técnica e historial de migración
```

Consulta [`ayni_app/README.md`](ayni_app/README.md) para el emulador, Supabase local,
pruebas de integración y generación del APK.
