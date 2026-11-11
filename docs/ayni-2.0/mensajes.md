# Mensajes sin internet (flujo 11)

Escribir a contactos de confianza y al barrio sin internet: el mensaje salta de celular en celular por la red cercana (Nearby Connections), como en BitChat. Si hay internet, los mensajes privados salen además por un buzón de Supabase que solo guarda sobres sellados.

Diseño: Figma `ayni2`, página «Rediseño v4», frames `240:3219` a `240:3585` (7 pantallas), y «Flujos actuales de la app», frame `241:858`.

## Pantallas y rutas

| Figma | Ruta | Archivo |
|---|---|---|
| 1 Bandeja sin internet / 7 Volvió el internet | `/mensajes` | `presentation/mensajes_screen.dart` |
| 2 Canal del barrio | `/mensajes/barrio` | `presentation/barrio_screen.dart` |
| 3 Conversación privada | `/mensajes/:contacto` (huella de su llave) | `presentation/conversacion_screen.dart` |
| 4 ¿Dónde está mi mensaje? | `/mensajes/:id/camino` | `presentation/camino_screen.dart` |
| 5 Agregar contacto de confianza | `/mensajes/contacto` y `/mensajes/contacto/escanear` | `presentation/contacto_screen.dart` |
| 6 Llevar mensajes de vecinos | `/perfil/llevar-mensajes` | `presentation/llevar_screen.dart` |

Entradas: atajo «Mensajes» en Inicio sin internet (`ir-mensajes`), Perfil («Mensajes sin internet» y «Llevar mensajes de vecinos») y la pantalla de Red cercana (`cerca-mensajes`).

## Cómo funciona

### Identidad y contactos

- Cada teléfono crea dos llaves P-256 la primera vez: una para acordar claves (ECDH) y otra para firmar (ECDSA, SHA-256, k determinista). Las privadas se guardan en la base cifrada `ayni.db` (`identidad_mensajeria`) y nunca salen.
- La llave pública (66 bytes) se identifica por su **huella** (SHA-256, 64 hex). Su **etiqueta** (16 hex, derivada de la llave de acuerdo) es la dirección seudónima de los sobres: no revela la llave ni el nombre.
- Un contacto de confianza se agrega en persona: escaneando su QR (`AYNI-C1:<llave>:<nombre>`) o comparando su **código de 12 cifras** («4821 · 7730 · 1956»), que llega por la red cercana cuando ambos abren «Contacto de confianza» (paquete `soy`). Nada pasa por el servidor.
- Solo se aceptan mensajes privados de contactos de confianza; los demás se descartan sin guardarse.

### Sobres sellados (mensajes privados)

```
SobreSellado (lo que ven quienes lo llevan y Supabase)
{"id": uuid, "p": etiqueta del destinatario, "c": creado ms, "e": caduca ms, "b": base64url}

b = efímera P-256 (33 B) ‖ nonce (12 B) ‖ AES-256-GCM(contenido)
clave = HKDF-SHA256(ECDH(efímera, destinatario), sal = efímera ‖ destinatario, info = "ayni-sobre-v1")
AAD = "ayni-sobre-v1|id|p|c|e"  → cambiar destino o caducidad rompe el sobre

contenido = {"de": llave del autor, "t": "texto"|"recibo", "x"|"r": ..., "f": firma ECDSA}
```

- Quien lo lleva no puede leerlo ni saber quién lo manda: el autor va dentro, cifrado.
- El destinatario responde con un **recibo** firmado (otro sobre, para el autor). Solo el recibo marca «Entregado».
- Vida: 24 h. Texto: hasta 400 caracteres.

### Red cercana (protocolo v2)

Viaja por la misma conexión de Nearby que el SOS (protocolo v1), solo entre teléfonos ya aceptados por la persona y presentados con `hola`. `NearbyCommunicationService` entrega estos paquetes a la extensión (`core/nearby/extension_nearby.dart`) con su propio límite (120 por minuto) y los envía **en la misma fila, detrás de los SOS pendientes**: el SOS siempre sale primero.

| Paquete | Datos | Para qué |
|---|---|---|
| `hola` | etiqueta propia, si lleva mensajes | Saber si el otro es destinatario o portador |
| `inv` | ids que tengo (barrio y sobres) | No mandar lo que el otro ya tiene |
| `lote` | hasta 12 elementos, ≤ 24 KB | Mensajes del barrio y sobres con sus copias |
| `ack` | ids aceptados | Contar portadores, soltar copias entregadas |
| `soy` | nombre y llave | «Los números coinciden» |

Reparto de sobres («rocía y espera»): un sobre propio sale con 8 copias. Si el otro es el destinatario, se le da. Si el otro lleva mensajes y aquí quedan más de una, se le da la mitad. Con una sola copia, solo se entrega al destinatario. Quien lleva sobres de vecinos guarda como máximo 40; si se llena, suelta los más antiguos.

«Llevar mensajes de vecinos» viene **apagado**. «Cuidar mi batería» (encendido) deja de llevar con menos de 20 % (`MensajesCanal.kt`, `BatteryManager`).

### Canal del barrio

Mensajes públicos firmados: nadie puede cambiarlos al pasarlos, pero el nombre lo pone quien escribe («sin verificar»). Cada celular los reenvía hasta 7 saltos y se borran a las 6 h. No viajan teléfonos: se ocultan al escribir y se rechaza el mensaje que traiga uno. **No se suben a Supabase**, porque serían contenido público sin moderación.

### Con internet

En cada sincronización en línea, después de vaciar la cola (los SOS primero), `MotorMensajes.sincronizarEnLinea`:

1. recoge del buzón los sobres para su etiqueta (`recoger_sobres`), los abre y los borra (`borrar_sobres`);
2. sube los sobres propios que esperaban, mensajes y recibos (`dejar_sobres`);
3. si la persona activó «Compartir mi internet», sube también los sobres de vecinos que lleva;
4. guarda el resumen de «Todo al día».

Migración: `supabase/migrations/20261110120000_sobres_sellados.sql` (rollback y prueba pgTAP en `supabase/rollback` y `supabase/tests`). La tabla no tiene políticas ni privilegios: solo se usa por las tres funciones, que exigen sesión (también anónima), limitan lotes y etiquetas y cortan a más de 300 sobres por hora (AY034, temporal). Los ids ya vistos se recuerdan 30 h en el teléfono, así que un sobre que vuelve a subir otro vecino no se duplica.

## Lo que no hace (todavía)

- **Solo en primer plano.** No hay servicio en segundo plano: con la app cerrada no se lleva ni se entrega nada.
- **Sin prueba física.** Se probó con una radio simulada (`test/mensajes/motor_mensajes_test.dart`) y en pruebas de interfaz. Falta probar con 3 o más celulares reales (A–B–C en línea) antes de darlo por bueno.
- **Migración sin aplicar.** Hay que validarla con `sudo supabase/tests/validar_migraciones_limpias.sh` y aplicarla.

## Riesgos conocidos

- La etiqueta que un celular dice tener en `hola` no se verifica. Un celular malicioso podría decir que es el destinatario: los portadores le darían una copia y soltarían la suya. No podría leerla, pero el mensaje se perdería por esa vía. El autor conserva su copia hasta el recibo.
- En el servidor, quien conozca una etiqueta (cualquier contacto) puede borrar los sobres pendientes de esa persona. No puede leerlos.
- El código de 12 cifras tiene unos 40 bits: sirve para compararlo en persona en el momento, no contra alguien que prepare una llave parecida con tiempo.
- Sin internet, los relojes pueden no coincidir. Se toleran 10 minutos; lo que llega «del futuro» o caducado se descarta sin castigar al otro celular.
- El canal del barrio puede recibir spam de cualquiera conectado. Lo frena el límite por minuto de la red cercana; no hay moderación.
- El APK crece por el modelo de ML Kit para códigos QR (`barcode-scanning` 17.3.0). No se ha medido en release.

## Verificación

- `flutter test test/mensajes test/ui/mensajes_ui_test.dart test/core/nearby`
- Prueba física sugerida: tres celulares A, B y C. A y C se agregan como contactos de confianza (QR). B activa «Llevar mensajes de vecinos». Sin internet: A conecta con B y escribe a C; B se aleja, conecta con C; C debe recibir el mensaje; B vuelve a A, y A debe ver «Entregado».
