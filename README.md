# Ayni — aplicación vecinal nativa para Android

Ayni es una app vecinal hecha en Flutter para Android. Sirve para ofrecer y pedir servicios y favores en el barrio y para pedir ayuda (SOS) en una emergencia. Sigue funcionando sin internet.

La app vive en [`ayni_app/`](ayni_app/) y el backend en [`supabase/`](supabase/). La rama de trabajo es `ayni-v4`.

## Qué hay de nuevo (2026-11-08)

### Rediseño v4

La interfaz se rehízo desde el Figma `ayni2`, página «Rediseño v4». El detalle está en [`IMPLEMENTATION_PLAN.md`](IMPLEMENTATION_PLAN.md).

- **Tokens de diseño** en `lib/app/tokens.dart`: color, espacio, radio y tipografía Figtree. Hay un solo tema; el rojo queda reservado a la emergencia.
- **Recursos:** fuente Figtree (licencia OFL) y 38 íconos SVG propios en `assets/`.
- **Componentes:** sistema `Ayni*` en `lib/shared/widgets/` (botón, campo, fila, caso, hoja, mosaico SOS, encabezado, etc.).
- **Navegación:** 4 pestañas (Inicio, Mapa, Publicar y Perfil). SOS, Servicios y Favores se abren desde Inicio.

### Funciones

| Flujo | Qué hace |
|---|---|
| Primer uso | Bienvenida, tutorial, consentimiento y permiso de ubicación. Sesión anónima automática, con opción de verificar la cuenta o ingresar. |
| Inicio según modo | Cambia según el modo **normal**, **sin internet** o **emergencia** (esta la declara una moderadora en el servidor). Muestra el estado real de la ubicación. |
| Servicios y Favores | Oficios por categoría, detalle de cada publicación, respuestas y «Mi favor». |
| Publicar | Asistente de 3 pasos con plantillas. Sin internet, la publicación queda en la cola y se envía sola al volver la red. |
| SOS | Pulsación de 3 s con 5 s para cancelar, «¿Qué pasa?» y estado del pedido. Sin internet ofrece código QR, SMS de respaldo (la persona revisa y envía) y red cercana. También permite retirar un SOS no enviado y usar la categoría «desaparecido». |
| Emergencia del vecino | Tablero de pedidos, «Voy en camino», recursos en el mapa y directorio de números oficiales. Solo puede responder quien tiene la cuenta verificada. |
| Moderación | Declarar una emergencia, ver la emergencia activa con su resumen y cerrarla. Sin el rol, se muestra la pantalla «Sin permiso». |
| Mi familia | Fichas con foto cifrada, fecha exacta o edad aproximada, contactos del hogar y SOS por familiar. «Se perdió» confirma y genera el reporte de persona desaparecida. Todo vive en una base cifrada aparte que **nunca se sincroniza**. |
| Buscar persona | Aviso de persona desaparecida y búsqueda familiar. |
| Perfil, mapa y ayuda | Datos de la cuenta, mis publicaciones, cola offline, mapa OSM (con lista si no hay red) y Ayuda. |
| Red cercana (Nearby) | Envío de SOS entre teléfonos sin internet mediante Nearby Connections, con base Mesh deshabilitada. **Experimental.** |
| Accesibilidad | Botón «Oír» (texto a voz), etiquetas TalkBack, letra grande y objetivos táctiles de 48 dp. |

### Backend (Supabase)

Migraciones aditivas, cada una con su rollback (`supabase/rollback/`) y su prueba pgTAP (`supabase/tests/`):

| Migración | Cambio |
|---|---|
| `20261107190000_privacidad_y_permisos` | RLS, `mi_perfil` y teléfono/ubicación nunca visibles a terceros |
| `20261108010000_ubicacion_aproximada_y_orden_distancia` | Ubicación aproximada y orden por distancia |
| `20261108020000_publicar_validado` | Publicación validada en el servidor |
| `20261108030000_sos_desaparecido` | Categoría SOS «desaparecido» |
| `20261108040000_resumen_emergencia` | Resumen de la emergencia para moderación |
| `20261108050000_responder_exige_cuenta_verificada` | Solo las cuentas verificadas responden pedidos |

## Estado verificado (2026-11-08, rama `ayni-v4` con el merge de `flutter/ayni-2.0` sin cerrar)

| Prueba | Resultado |
|---|---|
| `flutter analyze` | Sin problemas |
| `flutter test` | **414 correctas, 16 omitidas** (necesitan Supabase local) y **18 fallidas**, todas en `test/ui/perfil_test.dart` |

Las 18 fallas vienen del merge: la pantalla de Perfil que quedó no tiene las `Key` que esperan las pruebas del Rediseño v4 (por ejemplo, `perfil-cabecera`). Falta decidir qué versión de Perfil se queda.

**Sin verificar:**

- Red cercana (Nearby/Mesh) entre dos teléfonos físicos.
- SOS con TalkBack y en modo avión en un celular.
- `validar_migraciones_limpias.sh` con las migraciones del 2026-11-08.
- iOS.

El reconocimiento facial quedó fuera de alcance (decisión D2).

## Ejecutar en Android

Requisitos: Flutter 3.47.9, Android SDK, JDK 21 y un emulador o un dispositivo Android.

```bash
source ~/development/ayni-env.sh
cd ayni_app
flutter pub get
flutter run --dart-define-from-file=env/emulador.json
flutter analyze && flutter test
```

La configuración se pasa con `--dart-define-from-file`. Usa [`ayni_app/env/example.json`](ayni_app/env/example.json) como plantilla. Nunca incluyas una clave `service_role` en la aplicación.

## Estructura

```text
ayni_app/      aplicación Flutter nativa y proyecto Android
supabase/      migraciones, rollback, pruebas pgTAP, configuración y seed
docs/          documentación técnica (ayni-2.0/, seguridad/) e historial
presentacion/  material de la hackathon: video/ y ppt/
IMPLEMENTATION_PLAN.md  plan y estado del Rediseño v4
```

Consulta [`ayni_app/README.md`](ayni_app/README.md) para el emulador, Supabase local, las pruebas de integración y el APK.
