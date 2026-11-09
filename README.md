# AYNI 2.0

## Una comunidad más conectada, preparada para ayudarse

**AYNI** es una aplicación móvil vecinal que facilita ofrecer y solicitar servicios y favores, y coordinar pedidos de ayuda ante una emergencia. Está diseñada para que la comunidad pueda mantenerse organizada incluso cuando la conexión a internet es inestable.

> **Conecta a las personas de tu barrio con la ayuda que necesitan, cerca de casa.**

AYNI es una herramienta de coordinación comunitaria: no reemplaza a los servicios oficiales de emergencia ni garantiza la llegada de asistencia.

## El valor de AYNI

- **Activa el apoyo local:** reúne servicios, favores y solicitudes de ayuda en una experiencia móvil sencilla.
- **Ayuda a coordinar una respuesta:** permite publicar un SOS, consultar su estado y ofrecer ayuda desde el tablero comunitario.
- **Acompaña cuando la conexión falla:** conserva localmente elementos pendientes para sincronizarlos al recuperar internet; ofrece opciones de respaldo para compartir un SOS.
- **Protege información sensible:** aplica controles de acceso y minimización de datos; la información familiar se guarda en una base local cifrada y separada.
- **Diseñada para más personas:** incorpora lectura en voz alta, compatibilidad con TalkBack, tipografía ampliable y controles táctiles amplios.

## ¿Qué se puede hacer?

| Necesidad | Cómo ayuda AYNI |
|---|---|
| Encontrar apoyo en el barrio | Explorar servicios y oficios por categoría, ver publicaciones y consultar su cercanía aproximada. |
| Pedir u ofrecer un favor | Publicar solicitudes para pedir, ofrecer, prestar o donar, y responder a publicaciones de la comunidad. |
| Pedir ayuda | Crear un SOS, indicar qué ocurre y consultar el estado del pedido. Si no hay conexión, puede quedar guardado en el teléfono; también hay alternativas de respaldo como QR y SMS preparado para que la persona lo revise y envíe. |
| Organizar la respuesta vecinal | Consultar pedidos activos, ofrecer ayuda y revisar recursos y números oficiales desde el área de emergencia. Las respuestas están sujetas a verificación de cuenta. |
| Mantenerse al tanto | Usar el mapa, revisar publicaciones propias y consultar elementos pendientes de sincronización. |
| Cuidar a la familia | Guardar fichas familiares en un espacio local cifrado y separado, y acceder al flujo de reporte de una persona desaparecida. |

## Privacidad y seguridad

La confianza es esencial para una herramienta comunitaria. AYNI incorpora controles técnicos para reducir la exposición de datos personales:

- La ubicación de las publicaciones se presenta de forma aproximada; el acceso a información más precisa se limita a flujos autorizados.
- Las reglas del backend controlan quién puede consultar información y responder a determinados pedidos.
- La base local de la aplicación usa cifrado. La información de **Mi familia** se almacena por separado y no se sincroniza con el servidor.
- La configuración de la aplicación utiliza una clave pública de cliente. Las claves privilegiadas del servidor no deben incluirse en la app.

Estas medidas son parte de la implementación y no sustituyen una auditoría de seguridad, revisión legal o evaluación en un despliegue real.

## Estado del producto

AYNI 2.0 está en desarrollo y validación; no es todavía un servicio público de emergencias en producción. La versión documentada en esta rama es una aplicación Flutter para Android, conectada a Supabase para las funciones de comunidad y sincronización.

**Verificación automatizada en esta rama (`ayni-v4`):**

- `flutter analyze`: sin problemas.
- `flutter test`: **466 pruebas aprobadas, 0 fallidas y 16 omitidas**. Las omitidas corresponden a pruebas de integración que requieren iniciar Supabase local y proporcionar su configuración.

**Alcance aún pendiente o experimental:**

- La entrega de SOS entre teléfonos mediante Nearby es experimental y requiere validación con dos dispositivos Android físicos.
- La retransmisión Mesh multisalto está deshabilitada y no debe considerarse una función disponible.
- La experiencia completa no se ha validado en teléfonos físicos ni en situaciones reales de emergencia.
- iOS no está compilado ni probado.
- El envío de SMS requiere revisión y confirmación de la persona usuaria; no se presenta como envío automático.

Las pruebas automatizadas verifican comportamientos de software; no demuestran que una solicitud llegue a un rescatista ni que una emergencia pueda resolverse.

## Tecnología

- **Aplicación:** Flutter y Dart, con Android como plataforma objetivo actual.
- **Datos y sincronización:** Supabase; base local SQLite cifrada y cola para operaciones pendientes.
- **Mapa:** OpenStreetMap mediante `flutter_map`.
- **Diseño:** sistema visual AYNI v4, tipografía Figtree, componentes e iconografía propios.

## Ejecutar en Android

### Requisitos

Flutter 3.47.9, Android SDK, JDK 21 y un emulador o dispositivo Android.

```bash
source ~/development/ayni-env.sh
cd ayni_app
flutter pub get
flutter run --dart-define-from-file=env/emulador.json
```

Para ejecutar las comprobaciones automatizadas:

```bash
flutter analyze
flutter test
```

La configuración de ejemplo está en [`ayni_app/env/example.json`](ayni_app/env/example.json). Usa una configuración propia para el entorno local. **No incluyas claves `service_role` o secretas en la aplicación.**

Para preparar el backend local y ejecutar las pruebas de integración, consulta [`ayni_app/README.md`](ayni_app/README.md).

## Estructura del repositorio

```text
ayni_app/              Aplicación Flutter y proyecto Android
supabase/              Migraciones, pruebas, rollbacks y configuración
presentacion/          Material de presentación: video y pitch
docs/                  Documentación técnica y decisiones
IMPLEMENTATION_PLAN.md Plan y etapas del rediseño visual
```

## Colaboración y contacto

AYNI se desarrolla como una iniciativa de tecnología comunitaria. Para conocer el estado del proyecto, revisar su implementación o proponer una colaboración, abre una conversación en el repositorio.
