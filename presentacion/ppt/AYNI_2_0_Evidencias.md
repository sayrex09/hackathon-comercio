# AYNI 2.0 — Evidencias del pitch estratégico

Documento de respaldo de `AYNI_2_0_Pitch_Estrategico.pptx`. Cada afirmación del deck debe estar aquí, con su fuente o el comando que la produjo. Si algo no está aquí, no se dice.

- **Fecha de la verificación:** 8 de noviembre de 2026.
- **Repositorio:** `hackathon-comercio`, rama `integracion/v4-controlada`.
- **Commit verificado:** `6886781` («Inicio: vuelve el diseño amigable…»).
- **Referencia de producto:** `~/Downloads/AYNI_2_0_INFORME_MAESTRO_HERMES.md` (el archivo existe sin el sufijo «(2)»).

## 1. Pruebas ejecutadas en el commit `6886781`

Se ejecutaron sin reutilizar resultados antiguos, con el script `~/.hermes/cache/scratch/tests_head.sh`.

| Suite | Comando | Resultado |
|---|---|---|
| Análisis estático | `flutter analyze` | `No issues found!`, salida 0 |
| Pruebas de la app | `flutter test --reporter json` | **421 pasan, 0 fallan, 16 omitidas**, salida 0 |
| Integración con Supabase local | `flutter test test/integration --dart-define-from-file=env/local.json` | **16 pasan, 0 fallan**, salida 0 |
| Base de datos | `supabase/tests/validar_migraciones_limpias.sh` | Ciclo down/up de migraciones y **104 aserciones pgTAP, 0 fallos**, `VALIDACIÓN OK` |

**Las 16 omitidas** son exactamente las 16 pruebas de `test/integration/`. Sin las variables de Supabase local se omiten, y se ejecutan aparte en la segunda fila, donde pasan las 16. Se comprobó con el JSON del reporter, comparando nombre por nombre.

**Historial de fallos (se declara, no se oculta):** en el commit `a7d38b2` la integración daba 14/16. Fallaban 2 pruebas del SOS tras la migración `20261108050000_responder_exige_cuenta_verificada.sql`. En `9931e7b` pasan 16/16 (BUG-01: sin cuenta verificada no se ofrece ayuda).

**Cifras antiguas que el deck ya no usa:** «415/0/16» corresponde a `9931e7b`. No se cita porque el commit actual es `6886781`.

**Qué no cubre esto:**
- Ninguna prueba se hizo en un teléfono físico.
- No se compiló ni probó iOS.
- No hay servidor de producción. Todo es Supabase local en Docker.

## 2. Clasificación de funciones (Fase 1)

Niveles:
1. Implementado y verificado.
2. Implementado, pendiente de validación.
3. Prototipo experimental.
4. Propuesta de investigación.
5. Visión futura.

«Verificado» quiere decir pruebas automáticas, emulador Android y Supabase local. No incluye teléfonos físicos ni usuarios reales.

| Función | Nivel | Evidencia | Qué falta |
|---|---|---|---|
| Catálogo de oficios y filtros por categoría | 1 | Capturas `servicios.png` y `electricidad.png`; pruebas de UI | Uso real |
| Orden por cercanía y ubicación aproximada | 1 | Prueba de integración «otro vecino ve ubicación aproximada (50–150 m) y no lee la columna exacta por REST»; migración `20261108010000_ubicacion_aproximada_y_orden_distancia.sql` | — |
| Visto Bueno Vecinal (avales) | 1 | `supabase/tests/privacidad_permisos.test.sql` (reglas de `avalar`); captura `electricista-detalle.png` («3 vecinos le dieron su visto bueno») | — |
| Botones «Llamar» y «Escribir por WhatsApp» | 2 | Visibles en la captura; usan `url_launcher` | Que abran el marcador o WhatsApp en un teléfono físico |
| Favores: pedir, ofrecer, prestar, donar | 1 | Capturas `favores*.png` y `favor-escalera.png`; prueba «contacto de un pedido: oculto hasta ofrecer ayuda» | — |
| Publicar en 3 pasos | 1 | Captura `publicar.png` («Paso 1 de 3»); `supabase/tests/publicar_validado.test.sql` | — |
| Mapa con radios 500 m / 1 / 3 / 10 km | 1 | Captura `mapa.png` (`flutter_map`) | Las teselas requieren Internet |
| SOS guardado sin red | 1 | Prueba «sin red queda solo en el teléfono: ni “enviado” ni fila remota; al reconectar llega una sola vez» | Corte de red real |
| SOS recibido por el servidor | 1 | Pruebas «cola offline → reconexión → sin duplicados en Postgres» y «cambio de estado propio llega al servidor» | Servidor de producción |
| SOS atendido («Voy en camino») | 1 | Prueba «ofrecer ayuda autoriza la ubicación exacta; “voy en camino” pasa el SOS a en_atencion…»; `responder_verificada.test.sql` | No significa que llegó un rescatista |
| SOS entregado a un celular cercano (Nearby v1) | 3 | `lib/core/nearby/` (`nearby_connections`); pruebas del protocolo en host, simuladas | Prueba con dos Android físicos: `docs/ayni-2.0/prueba-fisica-nearby.md` dice «Estado: **NO EJECUTADA**» |
| SMS y código QR del SOS | 2 | Captura `sos-guardado.png` («Por mensaje (SMS)», «Mostrar código QR»); captura `sos-qr.png`; `qr_flutter` | Envío del SMS y lectura del QR en teléfonos físicos |
| Directorio de emergencia sin Internet | 2 | Atajo «Directorio de emergencia · Teléfonos y grupos, sin internet» en la app | Captura propia y prueba en teléfono físico |
| Base local cifrada | 1 | `ayni_app/pubspec.yaml`: `sqlite3` con `source: sqlite3mc` (SQLite3MultipleCiphers) | Auditoría externa |
| Pendientes de envío y sincronización | 1 | Captura `pendientes.png`; pruebas de `sync_supabase_local_test.dart` | — |
| Registro familiar en el celular | 1 | `lib/features/familia/` (la foto de referencia queda en la base cifrada); `test/familia/*` | — |
| Persona buscada / encontrada | 1 | `lib/features/busqueda/`; migración `20261108030000_sos_desaparecido.sql` con `sos_desaparecido.test.sql` | Uso real con moderación |
| Reconocimiento facial | 4 | **No hay código.** El informe maestro lo pone en P2 | Base legal, consentimiento, medición de precisión y sesgos |
| Ayni Sonar | 4 | **No hay código en la app.** `docs/ayni-2.0/05-nervi-auditoria.md` §2.3: se reprodujo en simulación el proyecto externo `sonar-phones` | Reimplementación limpia y mediciones físicas |
| Red mesh multisalto | 5 | `lib/core/nearby/mesh_relay_engine.dart`: «**No está implementada ni conectada.**» Su única implementación, `MeshRelayDeshabilitado`, nunca retransmite | 3+ teléfonos reales |
| Nervi (red de rescate) | 5 | Solo documentación: `docs/ayni-2.0/05-nervi-auditoria.md` | Sin integrar |
| iOS | 5 | Objetivo de Flutter; no hay compilación ni pruebas | macOS y dispositivos |
| Letra grande y accesibilidad | 1 | Pruebas de UI al 150 % y 200 %; captura de Inicio tomada con letra al 200 % | Pruebas con adultos mayores |

## 3. Datos del sonar (solo simulación, fuera de la app)

Fuente: `docs/ayni-2.0/05-nervi-auditoria.md`, §2.3. Simulación reproducida el 8 de noviembre de 2026.

- **Error de distancia:** como máximo 0,020 m.
- **Error de posición 3D:** 0,014 m.
- **De los 300 vóxeles más fuertes:**
  - el 82 % quedan a menos de 0,35 m de algún objeto;
  - **solo el 5 %** quedan a menos de 0,35 m de la «persona».

Conclusión: aun en simulación, el método no permite afirmar que un eco sea una persona.

El proyecto `VALKYR3000/sonar-phones` no tiene licencia, así que no se puede copiar su código.

En el deck estos números van solo en las notas del expositor, nunca como logro.

## 4. Cifras del Perú

Cada cifra se comprobó contra el documento original con `curl` y `pdftotext`. Hay copias en `~/.hermes/cache/scratch/peru/`, que no se versionan.

| Diapositiva | Dato | Cita | Fuente |
|---|---|---|---|
| 6 | 596 fallecidos | «El catastrófico sismo del 15 de agosto dejó un saldo de 434 mil 614 personas damnificadas, 221 mil 60 personas afectadas, 596 fallecidos…» | INDECI, *Compendio Estadístico de Prevención y Atención de Desastres 2007*. https://portal.indeci.gob.pe/direccion-politicas-y-planes/compendios-estadisticos/compendios/2007-2/ — capítulo leído en el PDF del Congreso: https://www2.congreso.gob.pe/sicr/cendocbib/con4_uibd.nsf/71A58D4A0EB5113B05257E7E0061BAB8/$FILE/1_pdfsam_5_desatres.pdf |
| 6 | Magnitud 7,9 | «El sismo de Pisco del 15 de agosto, 2007 (7.9Mw)…» | IGP: Tavera, Bernal y Salas, informe preliminar. http://hdl.handle.net/20.500.12816/1115 |
| 6 | Colapso de servicios | «…los servicios de agua, luz, teléfono e Internet, colapsaron totalmente en Pisco.» | INDECI, Compendio 2007 (misma fuente) |
| 14 | 64,5 % de hogares con Internet | «…el servicio de internet, disponible en el 64,5% de los hogares.» | INEI, *Las Tecnologías de Información y Comunicación en los Hogares: II Trimestre 2026*. https://www.gob.pe/institucion/inei/informes-publicaciones/8655560-las-tecnologias-de-informacion-y-comunicacion-en-los-hogares-ii-trimestre-2026 |
| 14 | 14,3 % con 60 años o más | «…de 5,7% en el año 1950 a 14,3% en el año 2026.» | INEI, *Situación de la Población Adulta Mayor: I Trimestre 2026*. https://cdn.www.gob.pe/uploads/document/file/10227239/8312507-situacion-de-la-poblacion-adulta-mayor-i-trimestre-2026.pdf |
| 14 (notas) | Ley N.° 29733 | Ley de Protección de Datos Personales | Norma peruana; se menciona como marco para la revisión legal del piloto |

**Discrepancia conocida.** El IGP habla de «la muerte de 600 personas» en una nota de 2020: https://www.gob.pe/institucion/igp/noticias/294466-pisco-2007-13-anos-de-un-sismo-devastador. El deck usa la cifra de INDECI (596) y siempre la atribuye a INDECI.

**Lo que el deck no cifra a propósito:**
- Ahorro de tiempo o dinero.
- Usuarios.
- Vidas salvadas.
- Resultados de pilotos.
- Metas del piloto.

Esas cifras no existen todavía. El piloto de la diapositiva 14 está diseñado para medirlas.

## 5. Capturas

Todas son reales, tomadas con `adb exec-out screencap -p` en `emulator-5554`, con la app `pe.ayni.app` y los datos de demostración de `supabase/seed.sql` («Usuarios demo»). Los nombres que aparecen (José Huamán, María Quispe, Rosa Mamani) son de esos datos de demostración, no de personas reales.

| Archivo | Diapositiva | Notas |
|---|---|---|
| `inicio.png` | 1 | Nuevo Inicio del commit `6886781`. Emulador con letra al 200 %. **El nombre de la cuenta se reemplazó por «Rosa»**, dibujado con Figtree (`~/.hermes/cache/scratch/redactar_inicio.py`) |
| `servicios.png`, `mapa.png` | 3 | Catálogo y mapa (500 m) |
| `electricista-detalle.png`, `electricidad.png` | 4 | Ficha con «3 vecinos le dieron su visto bueno» |
| `publicar.png`, `favor-escalera.png`, `favores-ofrecen.png` | 5 | — |
| `sos-que-pasa.png`, `sos-guardado.png` | 7 | Modo avión para simular la falta de señal |
| `pendientes.png`, `sos-qr.png` | 8 | El QR contiene un SOS de prueba |
| `mi-familia.png`, `buscar-persona.png` | 9 | En `mi-familia` el nombre del familiar se reemplazó por «Jorge» |

**Revisión de datos sensibles:**
- No aparecen teléfonos, correos ni direcciones exactas.
- No aparecen `ayni_app/env/` ni credenciales.
- Se revisó con grep sobre el PPTX, el PDF y los Markdown (ver README).

**Nota sobre el emulador:**
- Logcat registra eventos de eliminación y reemplazo del paquete a las 17:06 y a las 17:14 (`replacing=true`), mientras Android Studio estaba abierto en paralelo. Esos eventos no los provocaron las pruebas de esta verificación: empezaron a las 17:07 y se ejecutan en el host.
- Después de eso no se tomaron más capturas, para no interferir con la sesión del emulador. Por eso no hay captura propia del «Directorio de emergencia».

## 6. Lo que no se afirma

- Que el SOS llegue a rescatistas o a servicios oficiales.
- Que Nearby funcione entre teléfonos reales, o que exista una red mesh.
- Que Ayni detecte personas bajo escombros, o que reconozca rostros.
- Que funcione en iOS.
- Que existan alianzas institucionales. El deck no usa logos de instituciones.
- Que la app esté en otro idioma además del español. No hay soporte de quechua: `git grep -i quechua` en `lib/` no da resultados.
