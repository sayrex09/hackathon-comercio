x# Ayni 2.0: evidencias y fuentes de la presentación

Cada afirmación de `Ayni-2.0-pitch.pptx` sale de una de estas tres fuentes: una ejecución real del 8 de noviembre de 2026, el código del repositorio o un documento oficial. Lo que no se pudo verificar está en la sección 6.

## 1. Pruebas y compilación

Todo se ejecutó en esta máquina. La rama es `integracion/v4-controlada` y el commit, `9931e7b`. Este commit solo modifica `test/integration/paso6_supabase_local_test.dart` respecto de `a7d38b2`.

| Qué | Comando | Resultado |
|---|---|---|
| Análisis estático | `flutter analyze` (en `ayni_app/`) | `No issues found!`, código de salida 0 |
| Pruebas de la app | `flutter test --reporter json` | **415 pasan, 0 fallan, 16 omitidas**, código de salida 0 |
| Integración con Supabase local | `flutter test test/integration --dart-define-from-file=env/local.json` | **16 pasan, 0 fallan**, código de salida 0 |
| Base de datos (migraciones y RLS) | `supabase/tests/validar_migraciones_limpias.sh` | Ciclo down/up de las migraciones y **104 aserciones pgTAP, 0 fallos** (`VALIDACIÓN OK`) |
| APK | `ayni_app/build/app/outputs/flutter-apk/app-release.apk` | 71 MB, compilado el 8 nov 2026 a las 16:17. No se recompiló para la presentación |

Las 16 pruebas omitidas en la corrida normal son las mismas 16 de integración. Llevan `skip: saltar` porque necesitan Supabase local y se ejecutaron aparte, en la fila de integración.

### Fallo encontrado y corregido (se muestra en la diapositiva 11)

En `a7d38b2`, la integración dio **14 pasan y 2 fallan**:

- `SOS ofrecer ayuda autoriza la ubicación exacta…`: se esperaba un desvío menor de 1 m y hubo 109,2 m.
- `SOS contacto de un pedido: oculto hasta ofrecer ayuda`: se esperaba el contacto de prueba y llegó `null`.

La causa es la migración `20261108050000_responder_exige_cuenta_verificada.sql` (BUG-01). Desde ella, solo una cuenta verificada puede ofrecer ayuda y ver la ubicación exacta, y las dos pruebas usaban una cuenta sin verificar. El commit `9931e7b` las actualizó: ahora comprueban el rechazo sin verificar y el acceso con la cuenta verificada. Al repetir la ejecución, el resultado fue 16 de 16.

### Métricas del código

| Métrica | Valor | Cómo se midió |
|---|---|---|
| Archivos Dart en `lib/` | 144 | `find lib -name "*.dart" \| wc -l` |
| Líneas de Dart | 34 786 | `cat … \| wc -l` |
| Archivos `*_test.dart` | 44 | `find test -name "*_test.dart"` |
| Migraciones SQL | 8 | `supabase/migrations/` |
| Migraciones con rollback | 6 | `supabase/rollback/`; `init` y `cerrar_emergencia` no tienen |

## 2. Estado real por funcionalidad

| Funcionalidad | Estado | Evidencia |
|---|---|---|
| Modos normal, sin internet y emergencia | Listo | `lib/core/modos/`, `test/ui/modos_ui_test.dart`; capturas en modo avión |
| SOS: pulsación de 3 s y 5 s para cancelar | Listo | `segundosPulsacionSos = 3` y `segundosParaCancelar = 5` en `lib/features/emergencia/application/sos_en_curso.dart` |
| Cola sin internet y envío al volver la señal | Listo (con Supabase local) | Pruebas de `sync`; integración «sin red queda solo en el teléfono…» |
| SMS de respaldo | Listo, con un matiz | La app abre la mensajería con el texto y la ubicación ya escritos y **la persona confirma el envío** (`uriSms`, «Nunca llama ni envía nada») |
| Código QR | Listo | Captura `sos-qr.png`. El texto decodificado con `zbarimg` incluye qué pasa, un enlace de ubicación aproximada (3 decimales) y los números 105, 116 y 106 |
| «Mi familia» cifrada en el teléfono | Listo en emulador | SQLite3 Multiple Ciphers con clave de 256 bits en el Keystore (`docs/ayni-2.0/diagnostico-nearby-mesh.md`). El Keystore de un teléfono físico no se ha probado |
| Ubicación aproximada de 50–150 m | Listo | Migración `20261108010000_…`, `ubicacion_aproximada.test.sql` |
| Ofrecer ayuda solo con cuenta verificada | Listo | Migración `20261108050000_…`, `responder_verificada.test.sql` y la integración |
| Accesibilidad | Listo (con pruebas automáticas) | `toqueMinimo = 48` y botones de 56 de alto (`lib/app/theme.dart`). Escalas de texto de 150 % y 200 % en `ayni_encabezado_test.dart`, `familiar_form_ui_test.dart` e `indicadores_estado_test.dart`. Etiquetas en `semantica_acciones_test.dart` y `accesibilidad_test.dart`. **Sin sesión con usuarios reales** |
| Red cercana (Nearby v1, un salto) | Parcial | Implementada y probada con una radio simulada. `docs/ayni-2.0/prueba-fisica-nearby.md` dice: «Estado: **NO EJECUTADA**». Hay un defecto conocido: se pierde el `hola` si llega antes que `conectado`; la corrección está propuesta |
| Malla de varios saltos | Experimento | `mesh_relay_engine.dart` solo tiene contratos y `MeshRelayDeshabilitado` |
| Reconocimiento facial | Fuera de alcance | Decisión D2 de `IMPLEMENTATION_PLAN.md`: son datos biométricos, también de menores |
| iOS | No probado | Solo se compiló y probó Android |
| Teléfono físico y usuarios reales | No probado | Todo lo demostrado corre en emulador y en pruebas automáticas |

## 3. Fuentes externas

Cada fuente se descargó y se leyó entera; no se usaron fragmentos de buscadores. Las citas son textuales.

| Diapositiva | Dato | Cita o línea | Fuente |
|---|---|---|---|
| 2 | 596 fallecidos | «El catastrófico sismo del 15 de agosto dejó un saldo de 434 mil 614 personas damnificadas, 221 mil 60 personas afectadas, 596 fallecidos…» | INDECI, *Compendio Estadístico de Prevención y Atención de Desastres 2007*. https://portal.indeci.gob.pe/direccion-politicas-y-planes/compendios-estadisticos/compendios/2007-2/ |
| 2 | Magnitud 7,9 | «El sismo de Pisco del 15 de agosto, 2007 (7.9Mw), departamento de Ica – Perú (informe preliminar)» | IGP; Tavera, H., Bernal, I. y Salas, H. http://hdl.handle.net/20.500.12816/1115 (https://repositorio.igp.gob.pe/items/9ebfc65c-a85c-400d-913e-12c570692a42) |
| 2 | Colapso de servicios | «…asimismo los servicios de agua, luz, teléfono e Internet, colapsaron totalmente en Pisco.» | INDECI, Compendio 2007 (misma fuente) |
| 3 | 30 % de la telefonía fija | «En la zona del desastre aproximadamente un 30% de la planta externa del servicio de telefonía fija colapsó», en la sección «Colapso de comunicaciones (Fuente OSIPTEL – Resolución Presidencia 123-2007-PD-OSIPTEL)» | INDECI, Compendio 2007 |
| 3 | Saturación de llamadas y SMS | «…cuando los canales tradicionales, como llamadas o mensajes de texto, se ven saturados o interrumpidos debido a emergencias como sismos, lluvias intensas o tsunamis.» | MTC, nota de prensa del 10 ago 2025. https://www.gob.pe/institucion/mtc/noticias/1224044-mtc-recuerda-a-la-ciudadania-el-uso-de-la-linea-119-ante-emergencias-como-sismos-o-tsunamis |
| 4 | 95,9 % de hogares con telefonía móvil; 64,5 % con internet | «En el segundo trimestre de 2026, la telefonía móvil registró una amplia presencia en los hogares del país, alcanzando una cobertura del 95,9%. Le siguió el servicio de internet, disponible en el 64,5% de los hogares.» | INEI, *Las Tecnologías de Información y Comunicación en los Hogares: II Trimestre 2026*. https://www.gob.pe/institucion/inei/informes-publicaciones/8655560-las-tecnologias-de-informacion-y-comunicacion-en-los-hogares-ii-trimestre-2026 |
| 4 | 14,3 % de la población tiene 60 años o más | «…la proporción de la población adulta mayor de 5,7% en el año 1950 a 14,3% en el año 2026.» | INEI, *Situación de la Población Adulta Mayor: I Trimestre 2026* (Informe Técnico N.º 02, junio 2026). https://cdn.www.gob.pe/uploads/document/file/10227239/8312507-situacion-de-la-poblacion-adulta-mayor-i-trimestre-2026.pdf |
| 4 | 10,3 % con alguna discapacidad | «…alcanza la cifra de 3 millones 209 mil 261 personas, que representan el 10,3% de la población del país.» | INEI, *Perfil Sociodemográfico de la Población con Discapacidad, 2017*, resumen ejecutivo. https://www.inei.gob.pe/media/MenuRecursivo/publicaciones_digitales/Est/Lib1675/resumen.pdf |

**Copia del compendio de INDECI 2007 que se leyó:** el capítulo del sismo se leyó en el PDF que publica el Congreso: https://www2.congreso.gob.pe/sicr/cendocbib/con4_uibd.nsf/71A58D4A0EB5113B05257E7E0061BAB8/$FILE/1_pdfsam_5_desatres.pdf

**Discrepancia conocida:** el IGP da «la muerte de 600 personas» en la nota «Pisco 2007: 13 años de un sismo devastador» (2020): https://www.gob.pe/institucion/igp/noticias/294466-pisco-2007-13-anos-de-un-sismo-devastador. El deck usa el dato de INDECI (596) y siempre lo atribuye a INDECI.

Copias locales leídas: `~/.hermes/cache/scratch/peru/` (`congreso_comp2007.pdf`, que es el compendio de INDECI pese al nombre, `igp_pisco.html`, `mtc119.html`, `tic_ii26.pdf`, `am_i26.pdf` y `disc_resumen.pdf`). No se versionan.

**Cifras que se descartaron:** emergencias anuales del SINPAD (la serie del compendio de INDECI de 2025 no permitía asignar cada valor a su año sin ambigüedad), la magnitud esperada de un sismo en Lima y cualquier cifra de afectados que no estuviera en estos documentos.

## 4. Capturas: procedencia y datos personales

- Son capturas reales del emulador Android (1344×2992) con el paquete `pe.ayni.app`, tomadas con `adb exec-out screencap` el 8 nov 2026. Las de la diapositiva de SOS y las de canales se hicieron en **modo avión**.
- Se guardan en `capturas/` a la mitad de la resolución.
- **Datos reemplazados:**
  - El saludo «Hola, …» mostraba el nombre de la cuenta de prueba. Se cambió por el ficticio «Rosa Quispe Mamani» en `inicio-sin-internet.png`.
  - El familiar de prueba se cambió por «Jorge» en `mi-familia.png`.
  - Se usó la misma tipografía (Figtree) y el mismo color, y se avisa en el pie de las diapositivas 5 y 8.
- El QR contiene la ubicación simulada del emulador, no la de una persona.
- No se usaron capturas de SMS, perfil, directorio ni formularios con datos de prueba.
- No se incluye ningún contenido de `ayni_app/env/` ni ninguna clave. `env/local.json` contiene solo la clave anon de Supabase local; se comprobó que no es `service_role` ni `sb_secret_`.

## 5. Revisión simulada (control de calidad)

| Revisor | Crítica | Cambio aplicado |
|---|---|---|
| Jurado de hackathon | El título de la demo tapaba las capturas | Se acortó a «Un SOS sin internet, en cuatro pasos». |
| Jurado de hackathon | «Lo medimos hoy» deja de ser cierto si el deck se presenta otro día | Se cambió por una fecha explícita (8 nov 2026). |
| Jurado de hackathon | No se veía el fallo de pruebas | Recuadro «Sin esconder fallos» en la diapositiva 11. |
| Director empresarial | No quedaba claro qué gana una empresa | Línea «Para empresas» en la diapositiva 13 y pedido concreto en la 15. |
| Director empresarial | Pedía cifras de mercado | **No se agregaron**: no hay datos de mercado verificados. Se responde en el Q&A del guion. |
| Evaluador público | «Internet: probado» sin decir contra qué | La etiqueta dice ahora «Probado con Supabase local». |
| Evaluador público | La accesibilidad parecía validada con personas | El pie aclara que falta una prueba con adultos mayores reales. |
| Evaluador público | «Reconocimiento facial retirado» era impreciso | Ahora dice «fuera de alcance (datos biométricos)», como la decisión D2. |
| Diseño | Sombras del tema en barras y pastillas (LibreOffice) | Se quitó `<p:style>` en todas las formas. |
| Diseño | Viñetas desalineadas y textos que tocaban las líneas | Listas con sangría francesa y espaciado medido. |
| Diseño | «200 %» se partía en dos líneas | Espacio fino no separable antes de «%». |

El render final está en `render/` (15 PNG). Todas las fuentes del PDF son Figtree incrustada: `pdffonts` lista solo Figtree Regular, SemiBold y ExtraBold.

## 6. Lo que no se verificó

- **Teléfonos físicos.** Nada se ejecutó en un teléfono real, ni Nearby, ni el Keystore, ni el rendimiento.
- **Usuarios reales.** No hubo sesiones con adultos mayores ni con personas que usen TalkBack.
- **Supabase en la nube.** Todo se validó contra Supabase local en Docker.
- **Recompilación del APK.** No se recompiló para esta presentación. La captura viene del build instalado en el emulador el 8 nov a las 16:17.
- **Copia de la interfaz.** El texto de la app aún dice «Mi familia y los rostros» y «Datos y rostros en tu celular», aunque el reconocimiento facial está fuera de alcance. Se refiere a fotos guardadas en el teléfono (`selector_foto.dart`), pero puede confundir. Conviene revisar ese texto.
