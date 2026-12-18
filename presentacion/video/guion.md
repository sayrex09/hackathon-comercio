# Guion del video — Ayni (2–3 min)

Video: `ayni-demo.mp4` · Subtítulos: `subtitulos.srt` (también van incrustados en el video).
Se regenera con `python hacer_video.py` (o `python hacer_video.py --voz` para volver a generar la narración).

## Cómo se hizo

- **Voz:** sintética, Edge TTS `es-PE-CamilaNeural` (ritmo +5 %). No es una persona del equipo.
- **Pantallas:** grabaciones reales de la app en un emulador Android (`emulator-5554`) con
  `adb screenrecord`, contra Supabase **local**. APK debug compilado desde el commit `789e038`.
- **Datos:** de demostración. «Rosa», «Julio Quispe» y «Carlos Quispe» son personajes ficticios; los
  vecinos que aparecen salen de `supabase/seed.sql`. Los teléfonos y direcciones visibles son de
  instituciones públicas (Bomberos, SAMU, Serenazgo, hospital).
- **Diapositivas:** 1, 6 y 15 de `../ppt/AYNI_2_0_Pitch_Estrategico.pdf`.
- Las grabaciones están aceleradas (hasta 2×) y recortadas para que coincidan con la voz.

## Escenas

| # | Escena | Qué se ve | Narración |
|---|---|---|---|
| 1 | Problema | Diapositiva 6 (Pisco 2007, INDECI/IGP) | Después de un sismo o un huaico, el barrio puede quedarse sin luz, sin teléfono y sin internet. Así pasó en Pisco, en 2007. En esas horas, lo más difícil es saber a quién pedir ayuda y quién la necesita. |
| 2 | Qué es Ayni | Diapositiva 1 (portada) | Ayni es una app vecinal para Android. Sirve para encontrar servicios del barrio, pedir y ofrecer favores y, en una emergencia, pedir ayuda con un SOS. Está pensada para seguir funcionando cuando falla la señal. Hoy es un prototipo probado en emulador. |
| 3 | Día normal | Inicio → Servicios → Electricidad → Favores → Mapa | Así se ve un día normal. Rosa, una vecina de Miraflores, busca un electricista entre los servicios del barrio. En Favores ve lo que piden y ofrecen sus vecinos. Y en el mapa encuentra todo lo que tiene cerca. |
| 4 | Sin internet | Wi-Fi y datos apagados → Publicar (3 pasos) → «Lo guardamos» → vuelve la red → «¡Listo!» | Ahora, sin internet. Rosa pide un taladro prestado con el asistente de Publicar: tres pasos y frases ya escritas. Sin señal, la app lo guarda en una cola cifrada dentro del teléfono. Cuando vuelve la conexión, se envía solo. |
| 5 | Emergencia: SOS | Panel de moderación → declarar «Sismo» → modo emergencia → SOS 3 s → «¿Qué pasa?» → cuenta atrás de 5 s → «Tus vecinos ya pueden verlo» | Llega un sismo. Una moderadora del barrio declara la emergencia y la app cambia a modo emergencia. Para pedir ayuda, Rosa mantiene presionado el botón SOS tres segundos y elige qué pasa. Todavía tiene cinco segundos para cancelar. Después ve el estado de su pedido. |
| 6 | Emergencia: vecinos | Tablero → «Voy» → «Aviso guardado» → Recursos → ofrecer agua → Directorio | En el tablero de ayuda, los vecinos ven los pedidos y pueden avisar: voy en camino. Si la conexión falla, el aviso queda guardado y se envía después. También pueden ofrecer recursos, como agua, y consultar un directorio de números oficiales que funciona sin internet. |
| 7 | Mi familia | Mi familia → Julio → «Se perdió» → elegir datos → aviso publicado | En Mi familia, Rosa guarda los datos de sus familiares, cifrados y solo en su celular. Si alguien se pierde, el botón Se perdió crea un aviso de persona desaparecida, y ella decide qué datos ven los vecinos. |
| 8 | Cierre | Diapositiva 15 | Cada pantalla tiene un botón para escucharla. La app usa letra grande y tiene etiquetas para lectores de pantalla como TalkBack, pero aún falta probarla con usuarios reales. La red directa entre celulares cercanos todavía está en prueba. Nuestro siguiente paso es un piloto con un barrio real. Ayni: de vecinos conectados a comunidades preparadas. |

## Lo que el video NO afirma

- La red cercana (Nearby/Mesh) entre dos celulares: se menciona como «en prueba»; no aparece funcionando.
- Reconocimiento facial y Sonar: no aparecen (no hay código en la app).
- iOS: no se menciona; la app solo se ha compilado para Android.
- TalkBack: hay etiquetas de accesibilidad en el código, pero no hubo sesiones con usuarios de TalkBack.

## Nota sobre la escena 6

Al pulsar «Sí, voy ahora», la app muestra primero «Aviso guardado»: el aviso entra en la cola y se envía
segundos después (en la base local quedó registrado). La narración lo cuenta así, sin presentarlo como
confirmación inmediata.

## Pruebas del commit grabado (`789e038`)

Ejecutadas el 8 de noviembre de 2026 en un worktree limpio de ese commit:

- `flutter analyze`: sin problemas (código de salida 0).
- `flutter test`: 466 aprobadas, 0 fallidas, 16 omitidas.
- No se ejecutaron en este commit las pruebas de integración ni pgTAP.
