# AYNI 2.0 — Guion del expositor (pitch estratégico)

Acompaña a `AYNI_2_0_Pitch_Estrategico.pptx`. Las notas completas de cada diapositiva están dentro del PPTX: en PowerPoint, Ver → Notas. Este guion resume qué decir, en cuánto tiempo y cómo responder a las objeciones.

- **Duración objetivo:** 10 minutos de exposición y 5 de preguntas.
- **Personaje:** Rosa, una vecina de Miraflores. El personaje es ficticio y las capturas usan datos de demostración.
- **Regla de oro:** si algo no está en `AYNI_2_0_Evidencias.md`, no se afirma.

## Recorrido

| # | Diapositiva | Tiempo | Frase que debe quedar |
|---|---|---|---|
| 1 | Portada | 0:30 | «Lo que se construye en un día normal es lo que nos sostiene en un día difícil.» |
| 2 | El problema cotidiano | 0:40 | «La confianza existe en el barrio. Lo difícil es encontrarla a tiempo.» |
| 3 | Servicios cercanos | 0:45 | «El mejor servicio puede estar a una cuadra.» |
| 4 | Visto Bueno Vecinal | 0:45 | «La reputación la construyen los vecinos.» |
| 5 | Cadena de favores | 0:45 | «Ayni transforma la proximidad en oportunidades y la confianza vecinal en colaboración.» |
| 6 | Transición a emergencia | 0:40 | «Pero ¿qué ocurre cuando una necesidad cotidiana se convierte en una emergencia?» |
| 7 | SOS y sus cuatro estados | 1:00 | «Ayni nunca dice “enviado” si no puede demostrarlo.» |
| 8 | Sin Internet | 0:40 | «La solidaridad de los días normales se vuelve una red organizada de apoyo.» |
| 9 | Familia y reconocimiento facial | 0:50 | «Que la tecnología facilite la búsqueda familiar, respetando la identidad y la privacidad de cada persona.» |
| 10 | Ayni Sonar | 0:45 | «Es una pregunta de investigación, no un detector.» |
| 11 | Nearby | 0:40 | «Un salto, sin Internet. Todavía falta probarlo en la calle.» |
| 12 | Arquitectura y mesh | 0:40 | «La resiliencia digital no consiste en depender de una sola conexión.» |
| 13 | Evidencias y limitaciones | 0:50 | «421, 16 y 104 pruebas pasan hoy. Y estas cinco cosas todavía no están probadas.» |
| 14 | Impacto y piloto | 0:45 | «Un barrio, doce semanas, resultados medibles.» |
| 15 | Alianza y cierre | 0:40 | «AYNI: de vecinos conectados a comunidades preparadas.» |

## Demostración en vivo (opcional)

Solo si hay tiempo y el emulador o teléfono está preparado:

1. Inicio → Servicios → Electricidad → ficha de José → mostrar los vistos buenos.
2. Activar el modo avión → SOS → «¿Qué pasa?» → mostrar «Tu SOS está guardado».
3. Desactivar el modo avión → Pendientes de envío → se vacía.

**No demostrar Nearby** si no hay dos teléfonos Android físicos ya probados.

## Lo que nunca se dice

- Que el SOS llega a rescatistas, a la policía o a los bomberos.
- Que Ayni funciona como una red mesh, o que los mensajes llegan a todo el barrio.
- Que detecta personas bajo escombros.
- Que reconoce rostros.
- Que funciona en iPhone.
- Que tenemos alianzas con instituciones.
- Cualquier cifra de ahorro, de usuarios o de vidas salvadas.

## Simulación de tres evaluadores (Fase 7)

Se revisó el deck desde tres perspectivas. Para cada objeción se indica cómo responderla y qué se corrigió en el material.

### 1. Jurado de hackathon

**Objeción:** «¿En qué se diferencia de un grupo de WhatsApp del barrio?»
- **Respuesta:** WhatsApp no ordena por cercanía, no guarda avales y no funciona sin Internet. Tampoco distingue entre un SOS guardado y uno atendido. Ayni junta las tres cosas en una sola app: servicios, favores y emergencia.
- **Corrección:** la diapositiva 2 compara «Hoy» y «Con Ayni» sin nombrar marcas.

**Objeción:** «Dos diapositivas sobre cosas que no existen (sonar y reconocimiento facial) suenan a humo.»
- **Respuesta:** están etiquetadas como «Propuesta de investigación». La diapositiva 13 las pone en la tabla de lo que no está probado. Las pide el reto como visión, y las presentamos con sus límites.
- **Corrección:**
  - La ilustración del sonar lleva el rótulo «Ilustración conceptual · no es un resultado ni una captura».
  - Los números de la simulación van solo en las notas.

**Objeción:** «¿Cuántas pruebas fallan?»
- **Respuesta:** cero en el commit `6886781`. Además se declara el fallo anterior (14/16 en `a7d38b2`), ya corregido.
- **Corrección:** las 16 omitidas se explican en la diapositiva: son las de integración, que se ejecutan aparte y pasan.

### 2. Gerente de innovación empresarial

**Objeción:** «¿Cuál es el modelo de sostenibilidad?»
- **Respuesta:** hoy no tenemos un modelo validado y no inventamos ingresos. Opciones a evaluar en el piloto:
  - Servicio para municipalidades.
  - Patrocinio de responsabilidad social, sin publicidad dentro del SOS.
  - Funciones destacadas para trabajadores independientes.
  
  Las decidiremos con datos del piloto.
- **Corrección:** ninguna cifra económica en el deck. «Empresas con responsabilidad social» aparece como aliado en la diapositiva 14.

**Objeción:** «¿Qué riesgo asumo si me sumo?»
- **Respuesta:** un piloto de 12 semanas en un solo barrio, con un informe público de resultados y fallos. Lo que se pide es concreto (diapositiva 15).

**Objeción:** «¿Escala?»
- **Respuesta:** la base técnica (PostgreSQL con RLS) es estándar. No hemos hecho pruebas de carga, y lo decimos.
- **Corrección:** la diapositiva 13 declara «Sin servidor de producción».

### 3. Evaluador del sector público peruano

**Objeción:** «¿Datos personales y menores?»
- **Respuesta:**
  - La familia se guarda solo en el celular, cifrada.
  - Las publicaciones de búsqueda no llevan nombres, fotos ni datos de menores.
  - La ubicación es aproximada (50 a 150 m) y la exacta solo la ve quien ofrece ayuda y está autorizado.
  - Para el piloto pedimos una revisión según la Ley N.° 29733.
- **Corrección:**
  - La diapositiva 9 lista cinco condiciones para cualquier trabajo con reconocimiento facial.
  - La diapositiva 15 pide la revisión legal.

**Objeción:** «¿Esto compite con el 105, el 116 o la línea 119?»
- **Respuesta:** no. Ayni no sustituye a los servicios oficiales, y la pantalla del SOS muestra «Llamar al 105».
- **Corrección:** la diapositiva 6 lo dice en el propio slide, no solo en las notas.

**Objeción:** «¿Y las personas mayores, o quienes no tienen Internet?»
- **Respuesta:**
  - El 14,3 % de la población tiene 60 años o más y solo el 64,5 % de los hogares tiene Internet (INEI, 2026).
  - Por eso hay letra grande, con pruebas al 150 % y al 200 %, y un modo sin Internet.
  - La app está solo en español; quechua y aimara no están soportados.
- **Corrección:** los dos datos del INEI van en la diapositiva 14, con la fuente.

**Objeción:** «¿Qué haría la municipalidad?»
- **Respuesta:** dar respaldo para elegir el barrio y coordinar el simulacro de las semanas 9 y 10. No se pide presupuesto público en esta etapa.

## Preguntas difíciles: respuestas cortas

- **«¿No fueron 600 muertos en Pisco?»** El IGP habla de 600 en una nota de 2020. INDECI registra 596 en su compendio de 2007, y usamos el dato oficial con su fuente.
- **«¿Lo probaron en teléfonos reales?»** Todavía no. Todo lo mostrado se probó en el emulador Android con una base de datos local. La prueba física es lo primero del piloto.
- **«¿Y en iPhone?»** No está verificado. Flutter lo permite, pero no lo hemos compilado ni probado.
- **«¿Quién modera los avisos de personas desaparecidas?»** El servidor tiene un rol de moderador, y un vecino no puede ascenderse a sí mismo (hay una prueba de integración de eso). La moderación de avisos con personas reales todavía no se ha probado.

## Antes de presentar

- [ ] Agregar el contacto del equipo en la diapositiva 15. No estaba disponible al generar el deck.
- [ ] Si cambia el código, volver a ejecutar las pruebas y actualizar las cifras de la diapositiva 13 y de `AYNI_2_0_Evidencias.md` con el nuevo commit.
- [ ] Ensayar con cronómetro. El objetivo son 10 minutos.
