# Integración selectiva de `happyface` en Ayni 2.0 (Flutter) — Fase 1: auditoría

Rama de trabajo: `feat/ayni-happyface-integration`, creada desde `flutter/ayni-2.0` @ `2568650`.
No se hizo merge, rebase ni cherry-pick de `happyface`; esa rama no se modificó.
Todo lo que aparece aquí sale de `git` y de leer el código de ambas ramas en esta sesión.

## 1. Estado del repositorio

| Dato | Valor |
|---|---|
| Raíz Git | `/home/kurumi/Desktop/Devin/hackathon-comercio` |
| Rama base | `flutter/ayni-2.0`, en `2568650 ux ui` |
| Rama comparada | `origin/happyface`, en `64b951d` |
| Ancestro común | `b2350ca mejorado` |
| Divergencia | `happyface` lleva 4 commits propios y `flutter/ayni-2.0` lleva 10 |
| Worktree | Hay dos cambios sin commit de la tarea anterior de Supabase: `.vscode/launch.json` y `ayni_app/tool/dev_local.sh`. Ninguno entra en los commits de esta integración. Hay otro worktree, `hackathon-comercio-sec`, en `fix/privacidad-permisos`, que no se toca. |

`AGENTS.md` solo contiene el bloque de reglas de Next.js que genera `next dev`. No trae instrucciones para Flutter.
Las convenciones de la app Flutter están en `docs/ayni-2.0/` (01–03, `nearby.md` y `diagnostico-nearby-mesh.md`).

## 2. Qué trae `happyface`

`happyface` **no cambia `ayni_app/`**: su copia es la de la PR #1, que es anterior a la Flutter actual. Todo lo nuevo pertenece a la PWA:

| Área | Archivos | Qué hace |
|---|---|---|
| Carga familiar | `src/lib/familia.ts`, `src/app/familia/page.tsx`, `src/components/familia-seccion.tsx`, `src/lib/db.ts` (v2) | Registra familiares con nombre, parentesco, edad, señas, foto y vectores faciales en **IndexedDB sin cifrar**. `reportarDesaparecido` publica un SOS (`emergencia_reporte`, categoría `desaparecido`). `marcarEncontrado` lo retira de la cola, o lo pasa a `resuelta`. |
| Rostro | `src/lib/rostro.ts`, `src/lib/vectores.ts`, `src/app/rostro/page.tsx`, `public/models/face/*` (6,6 MB) | Usa `@vladmandic/face-api` (TinyFaceDetector, landmarks 68 tiny y reconocimiento de 128 dimensiones) en el navegador. Compara con distancia euclidiana y umbral fijo de 0,6. No tiene detección de vida ni evaluación de la tasa de error. |
| Red cercana | `src/lib/red-cercana.ts`, `src/lib/sos-codec.ts`, `src/components/red-cercana-panel.tsx` | Trama binaria `AYNI1.` + base64url con CRC16. Difunde a todos (gossip) con hasta 6 saltos, descarta repetidos por id y reenvía hasta 30 SOS recientes (48 h) a cada teléfono nuevo. |
| Android | `android/` (Capacitor 8, `pe.ayni.vecinal`), `AyniNearbyPlugin.java` | Nearby `P2P_CLUSTER` con **`acceptConnection` automático** y sin código de verificación. |
| SQL | `20261107180000_sos_mas_recientes.sql`, `20261107200000_sos_recientes_con_privacidad.sql` | Recrean `publicaciones_cercanas` con el parámetro `p_orden`. |
| Ruido | `graphify-out/` (unas 13.600 líneas), `scripts/prueba-masiva.mjs` | Artefactos de herramientas. **No se portan.** |

## 3. Matriz de equivalencias

| Función en happyface | Equivalente en Flutter | Decisión |
|---|---|---|
| Familiar: nombre, parentesco y edad | `FamiliaMiembros`: nombre, parentesco y `anioNacimiento`, en una BD cifrada aparte | Ya existe |
| Señas y descripción física | `PerfilesBusqueda`: descripción, estatura, señas, ropa y lugares | Ya existe, y es más completo |
| Contactos de emergencia | `ContactosEmergencia` | Ya existe (happyface no lo tiene) |
| Autorizar qué se comparte | `camposAutorizados` + `CampoCompartible` + `fichaCompartible()` | Existe, pero **no queda registro** de quién autorizó qué ni cuándo → **añadir** |
| Reportar desaparecido (SOS) | — | **Portar** (Fase 2) |
| Marcar como encontrado | — | **Portar** (Fase 2), con la cola existente (`cambio de estado` → `resuelta`) |
| Foto y vectores faciales | — | Fase 3, experimental, en su propia BD cifrada |
| Trama compacta y CRC | Protocolo JSON v1 (4 KB máx.), zona con 2 decimales | Por ahora **no** se porta la trama. La v1 ya cabe en un payload de Nearby. La idea de un recorte UTF-8 seguro sí sirve. |
| Gossip con TTL 6 | `MeshRelayEngine`: interfaces y `MeshRelayDeshabilitado` | **Portar el concepto** (descartar repetidos, contador de saltos, reenvío acotado al conectar) sobre el diseño Mesh v2 **firmado** |
| Aceptar conexiones sin más | Código de autenticación mostrado al usuario + `hola` + ACK | **No se porta** |
| `p_orden = 'recientes'` | La Flutter ordena por distancia (`20261108010000`) | **No se portan esas migraciones** (ver R1) |

## 4. Riesgos e incompatibilidades detectados

- **R1 — Sobrecarga de `publicaciones_cercanas`, la más crítica.**
  - `happyface` deja la versión de 8 parámetros (`…, p_id, p_orden`).
  - `20261108010000_ubicacion_aproximada_y_orden_distancia` (Flutter) hace `create or replace` de la de 7 parámetros sin borrar la de 8.
  - Si ambas ramas se aplican a la misma base, conviven dos sobrecargas. Las llamadas sin `p_orden`, como la de `api_supabase.dart`, quedan ambiguas para PostgREST (error PGRST203) y **la descarga de la app Flutter se rompe**.
  - **Reproducido** en el Postgres local, dentro de `begin … rollback`. Al crear la función de 8 parámetros de happyface sobre el esquema Flutter quedan 2 sobrecargas, y la llamada con los argumentos de la app falla con `function public.publicaciones_cercanas(...) is not unique`. Tras el `rollback` queda 1 función.
  - Mitigación: no portar esas dos migraciones. Si se quiere el orden «recientes», hacerlo en el cliente o con una migración nueva que borre **ambas** firmas y deje una sola.
- **R2 — Categoría `desaparecido`.** No está en `privado.categorias_publicacion` (`20261108020000`) ni en `catalogo.dart`. `publicar_validado` la rechazaría con AY010. Hace falta una migración aditiva más el catálogo de Dart, o bien usar `otro`.
- **R3 — Nearby de happyface, inseguro para difundir a ciegas:**
  - acepta cualquier conexión;
  - CRC16 da integridad pero **no autenticidad**: se puede falsificar o reproducir cualquier SOS;
  - deduplicar por id permite *ID squatting*: un SOS falso con el id de uno real hace que se descarte el verdadero;
  - viaja con coordenadas a 1e-6 (unos 0,1 m) y con el **teléfono de contacto**;
  - acepta fechas de hasta 7 días atrás.

  La Flutter v1 ya evita casi todo esto: zona con 2 decimales, sin contacto en el paquete, confirmación por código, ACK por salto y máximo 24 h.
- **R4 — Datos familiares y biométricos sin cifrar en happyface** (IndexedDB). La Flutter los guarda en SQLite3MC con su propia clave. Nada se migra desde la PWA.
- **R5 — Rostro.**
  - `face-api` es JavaScript y WebGL, y no se puede ejecutar desde Dart.
  - Un modelo TFLite tiene que cumplir dos licencias: la del código y la de los **pesos y datos de entrenamiento**. Varios modelos MobileFaceNet públicos se entrenaron con conjuntos de uso no comercial o retirados. Se debe verificar antes de incluir pesos.
  - Además faltan la detección de vida y la medición de la tasa de falsas aceptaciones y falsos rechazos.
- **R6 — Dos proyectos Android** (`android/`: Capacitor `pe.ayni.vecinal`; `ayni_app/android/`: Flutter `pe.ayni.app`). No chocan, pero **no se introduce Capacitor** en `ayni_app`.

## 5. Plan de commits (prioridad acordada)

| Fase | Commits previstos | Puerta |
|---|---|---|
| 1 | `docs: auditoría happyface → Flutter` (este documento) | — |
| 2 | 2a. BD familia v1→v2: `solicitudes_busqueda` + `autorizaciones_compartir`, solo tablas nuevas, con prueba de migración y bajada documentada · 2b. Repositorio: crear, activar, encontrada y cancelada, más registro de autorización · 2c. Puente `features/busqueda/` (fuera de `familia`, que sigue sin red) → publicar SOS por la cola offline con **solo** los campos autorizados · 2d. UI «Buscar persona» | `flutter analyze` sin avisos, `flutter test` verde, APK |
| 4 | Protocolo v2 firmado (Ed25519) → `MeshRelayEngine` real (vistos, tránsito, saltos, caducidad) → `RadioFalsa` con topología A–B–C | Pruebas **SIMULADAS**. La malla solo se da por verificada con 3 teléfonos |
| 5 | Prueba física con 2 teléfonos y luego con 3 (A→B→C) | Solo con resultados reales |
| 6 | UI por tarjetas con tareas en 3 toques o menos | Pruebas de widgets |
| 3 | Rostro experimental en BD cifrada aparte, con consentimiento y borrado | Licencia del modelo verificada |

Línea base de las pruebas antes de tocar código: `flutter analyze` sin problemas y `flutter test` con +204 ~15 −0.
