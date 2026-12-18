# Nervi Rescue Network — Fase 1: auditoría, matriz y plan (2026-11-08 -05)

Todo lo de este documento sale de comandos ejecutados el 2026-11-08 (git, flutter, python, psql local).
Las secciones 1–6 se escribieron **antes** de crear la rama; la sección 7 registra lo ejecutado después
de que el usuario aprobó las decisiones de la Fase 1.

## 1. Estado del repositorio (verificado)

| Dato | Valor |
|---|---|
| `flutter/ayni-2.0` (local = origin) | `1df9c2f` — base común de todas las ramas Flutter de trabajo |
| `main` local | `3749a45`, 34 commits **por detrás** de `origin/main` (`f719b80`), 0 por delante. No se toca |
| `origin/happyface` | `64b951d` (PWA Next.js + Capacitor) |
| `AGENTS.md` | Solo el bloque de reglas de Next.js. **Nada para Flutter**; las convenciones están en `docs/ayni-2.0/` |

Ramas de trabajo existentes (todas salen de `1df9c2f`, ninguna con push):

| Rama / worktree | Commits propios | Sin comitear | Salud |
|---|---|---|---|
| `feat/ayni-ui-rediseno` (repo principal) | `252d27f`, `9c73e4b`, `5271fbd`, `9924b2b` (D2) | `inicio_screen.dart` (WIP + D1), `perfil_screen.dart` (cambio ajeno de las 01:51) | analyze limpio, 233/0/16 |
| `feat/ayni-happyface-integration` (`hackathon-comercio-happyface`) | `c31a74d` auditoría happyface | **15 archivos: Fase 2 de familia/búsqueda** (BD familia v2, `features/busqueda/`, migración `sos_desaparecido`, tests) | **analyze limpio, `flutter test` +241 ~16 −0** (hoy) |
| `feat/nearby-prueba-fisica` (`hackathon-comercio-nearby`) | `f8e92a3` fix «hola temprano», `88f12ac` kit prueba física | — | — |
| `fix/privacidad-permisos` (`hackathon-comercio-sec`) | 0 sobre flutter | — | no se toca |

Dispositivos: `emulator-5554` y **Motorola edge 30 fusion `ZY22G8FBCW` conectado**. Solo hay **un** teléfono físico.

## 2. Auditoría de las tres fuentes

### 2.1 Flutter (`ayni_app`)

- **Familia** (`features/familia`): BD propia SQLite3 Multiple Ciphers, clave de 256 bits en Keystore, separada de la BD vecinal. Tablas `FamiliaMiembros`, `ContactosEmergencia`, `PerfilesBusqueda` (descripción, estatura, señas, ropa, lugares, `camposAutorizados`). `CampoCompartible` con datos médicos solo por autorización explícita. Sin red por diseño.
- **Fase 2 sin comitear** (worktree happyface): BD v2 con `SolicitudesBusqueda` (borrador → activa → encontrada | cancelada; `fichaJson` congela lo autorizado) y `AutorizacionesCompartir` (finalidad, campos, otorgada/revocada). `features/busqueda/` publica el SOS «desaparecido» por la cola offline con **solo** los campos autorizados. Migración Supabase aditiva `20261108030000_sos_desaparecido` (+ rollback + test SQL).
- **Nearby** (`core/nearby`, 1916 líneas): v1 directo de 1 salto, `P2P_CLUSTER`, código de emparejamiento visible en ambos lados, `hola`/`sos`/`ack`, ACK por salto con reintento, TTL ≤ 24 h (SOS 6 h), zona a 2 decimales, sin teléfono ni autor en el paquete. Probado con `TransporteFalso`/`RadioFalsa` (memoria) y en emulador con un solo equipo. **Nunca entre dos teléfonos.**
- **Mesh** (`mesh_relay_engine.dart`): solo contratos (`PoliticaMesh`, `DecisionMesh`, `RegistroVistos`, `AlmacenTransito`, `RegistroRevocaciones`) y `MeshRelayDeshabilitado`. El v1 rechaza saltos ≠ 0.
- **Geo**: `geolocator`; tras D2 el indicador distingue GPS de esta sesión / última ubicación con hora / no disponible. No hay proximidad Bluetooth ni distancia acústica.
- **Criptografía**: solo cifrado en reposo. **No hay ninguna biblioteca de firma ni cifrado de mensajes** en `pubspec.yaml`.

### 2.2 happyface (PWA, `origin/happyface`)

No cambia `ayni_app/`; todo es PWA (detalle en `docs/ayni-2.0/04-integracion-happyface.md` de la rama happyface-integration).

| Archivo | Qué aporta | Problemas |
|---|---|---|
| `src/lib/familia.ts`, `db.ts` v2 | Familiar con nombre, parentesco, edad, señas, foto y vectores | **IndexedDB sin cifrar** |
| `src/lib/red-cercana.ts` | Gossip TTL 6 saltos, dedupe por id, reenvío de ≤ 30 SOS (48 h) al conectar | Dedupe por id permite *ID squatting* |
| `src/lib/sos-codec.ts` | Trama `AYNI1.` + base64url + CRC16 | CRC no autentica: SOS falsificables y reproducibles; coordenadas a ~0,1 m y teléfono de contacto en claro |
| `AyniNearbyPlugin.java` | Nearby `P2P_CLUSTER` | `acceptConnection` automático, sin código |
| `src/lib/rostro.ts`, `vectores.ts`, `public/models/face/*` (6,6 MB) | `@vladmandic/face-api`: TinyFaceDetector + landmarks 68 + descriptor 128-D; euclídea, umbral fijo 0,6 | JS/WebGL (no ejecutable desde Dart); sin detección de vida; umbral sin calibrar; licencia de pesos sin verificar |

Reutilizable como **idea**, no como código: dedupe + contador de saltos + reenvío acotado al conectar; recorte UTF-8 seguro. No se porta: trama/CRC, aceptación automática, migraciones `p_orden` (rompen `publicaciones_cercanas` por sobrecarga, R1 ya reproducido).

### 2.3 Sonar Phones (`VALKYR3000/sonar-phones`)

- Un solo commit (`25004ec`, 2026-11-07), 763 líneas: `server.py` (aiohttp + HTTPS autofirmado), `static/index.html`, `radar.html`, `test_sim.py`.
- Los teléfonos son **navegadores** que emiten/graban; todo el procesamiento ocurre en el servidor Python: chirp + envolvente/correlación (estilo BeepBeep), MDS + alineación para posiciones, retroproyección en rejilla, mapa de atenuación por enlaces.
- **Reproducido hoy** en un venv de scratch (`nervi/sonar_sim.log`): error máx. de distancia **0,020 m**, error de posición 3D **0,014 m**; de los 300 vóxeles más fuertes, 82 % caen a < 0,35 m de algún objeto y **solo 5 % a < 0,35 m de la «persona»**. Es una simulación ideal (sin ruido real, sin latencia de audio Android, sin AEC/AGC): no dice nada sobre teléfonos reales, y la propia simulación no distingue personas.
- `test_sim.py` no tiene funciones `test_`: es una simulación, no una suite.
- **Sin licencia** (`license: null`, sin `LICENSE`): todos los derechos reservados. **No se puede copiar código** a AYNI sin permiso escrito del autor. Sí se pueden reimplementar los métodos publicados (BeepBeep, Peng et al. 2007; MDS clásico) desde la literatura.

## 3. Matriz de compatibilidad (pedido vs. realidad)

Leyenda de estado (§22 del pedido).

| Capacidad pedida | Existe en | Estado actual | Acción propuesta |
|---|---|---|---|
| Registro familiar privado cifrado | Flutter | **Implementada y probada** (host + emulador) | Reusar |
| Perfil de búsqueda con campos autorizados | Flutter + WIP | Implementada y probada (host) | Reusar |
| Registro de consentimientos | WIP happyface | Implementada (host, sin comitear) | Comitear tras aprobación |
| Retención / caducidad de búsquedas | — | No implementada | Fase 2: `expiraEn` + purga |
| Solicitud con id opaco y 9 estados | WIP (4 estados) | Implementada parcialmente | Fase 2: ampliar estados sin romper los 4 actuales |
| Reporte de posible encuentro | — | No implementada | Fase 2 (local) / Fase 4 (por Mesh, cifrado) |
| Aviso «posible reporte, identidad no confirmada» + verificación humana | — | No implementada | Fase 2 |
| Nearby directo A↔B | Flutter v1 | Validada por simulación; **pendiente de prueba física** (hace falta 2.º teléfono) | Fase 3: cherry-pick `f8e92a3` + F1–F10 |
| Protocolo v2 firmado (Ed25519), anti-repetición, revocación | Diseño en `diagnostico-nearby-mesh.md` §4 | No implementada | Fase 4 (requiere dependencia cripto) |
| Mensajes privados E2E (X25519 + AEAD) | Diseño | No implementada | Fase 4 |
| Store-and-forward multisalto | Contratos | No implementada | Fase 4, **simulada**; física con 3 teléfonos |
| Reconocimiento facial | happyface (JS) | **Experimental** en PWA; nada en Flutter | Fase 5, aislado, tras verificar licencia del modelo |
| Sonar distancia/posición | sonar-phones (Python) | Validada por simulación (fuera de AYNI) | Fase 6, laboratorio aparte, sin copiar código |
| Detección de sonidos humanos | — | No implementada | Solo investigación; nunca como función |
| Geo: GPS vs. guardada | Flutter (D2) | Implementada y probada (emulador) | Reusar |
| Geo: proximidad Bluetooth / distancia acústica | — | No implementada | Fase 4 / Fase 6, siempre etiquetadas como estimación |
| Datos vecinales en Supabase separados de familia | Flutter | Implementada (BD y claves separadas; familia nunca sincroniza) | Mantener y probar con test de «nunca en la outbox» |

## 4. Arquitectura de integración (sin módulos nuevos innecesarios)

Los diez nombres «Nervi*» se mapean a lo que ya existe; solo se crean dos carpetas nuevas.

| Nombre del pedido | Dónde vive | Nuevo |
|---|---|---|
| NerviCore / NerviStorage | `core/db`, `core/sync` existentes | No |
| NerviFamily | `features/familia` | No |
| NerviSearch | `features/busqueda` (WIP) | Ampliar |
| NerviMesh | `core/nearby` (+ `mesh_relay_engine.dart` real) | Ampliar |
| NerviSecurity | `core/nearby/firma_*.dart` o `core/seguridad/` | Sí (pequeño) |
| NerviGeo | `features/ubicacion` + indicadores | No |
| NerviSync | `core/sync` | No |
| NerviFace | `experimental/rostro/` con BD cifrada propia, desactivado por defecto | Sí, aislado |
| NerviSonar | Fuera de la app: `labs/nervi-sonar/` (o repo aparte) | Sí, aislado e independiente de Mesh |

## 5. Plan incremental (cada fase cierra con puerta y espera aprobación)

| Fase | Contenido | Puerta de salida | Requiere |
|---|---|---|---|
| 1 | Esta auditoría + crear rama de integración | Documento comiteado | Decisiones A–B |
| 2 | Comitear Fase 2 WIP en commits pequeños; ampliar estados, id opaco, caducidad/purga, reporte de posible encuentro local, aviso «identidad no confirmada» y verificación humana | analyze 0, test verde, prueba de migración v2→v3, prueba de «familia nunca en la outbox», APK | — |
| 3 | Cherry-pick `f8e92a3`; F1–F10 entre dos teléfonos | Resultados reales en `prueba-fisica-nearby.md` | **2.º teléfono** |
| 4 | Protocolo v2 firmado, ACK por salto, store-and-forward, revocación, E2E; `RadioFalsa` con topología A–B–C | Pruebas **SIMULADAS** verdes; física solo con 3 teléfonos | Decisión C, **3 teléfonos** |
| 5 | Rostro experimental local, consentimiento, borrado, FAR/FRR con conjunto propio autorizado | Informe de precisión; nunca decide identidad | Decisión D |
| 6 | Sonar: reimplementación limpia en laboratorio, mediciones físicas con cinta métrica | Tabla estimado vs. medido | Decisión E, 2+ teléfonos |
| 7 | Regresión, seguridad, batería, APK de laboratorio, informe final | Informe con estados verificados | — |

## 6. Riesgos principales

1. Una sola unidad física: Nearby (F1–F10) y Mesh no se pueden verificar; solo simular.
2. Sin biblioteca criptográfica no hay firma ni E2E; añadirla es una dependencia nueva.
3. Rostro: licencia de pesos y datos de entrenamiento sin verificar; sin detección de vida; riesgo con menores.
4. Sonar: código sin licencia; la simulación no modela el hardware Android.
5. Tres ramas paralelas (`ui-rediseno`, `happyface-integration`, `nearby`) que habrá que reunir sin merges automáticos.

## 7. Fase 1 ejecutada (2026-11-08)

### Decisiones del usuario

| Tema | Decisión |
|---|---|
| Rama | `feat/nervi-rescue-network` desde `feat/ayni-happyface-integration` (`c31a74d`), llevando la Fase 2 sin comitear |
| Cherry-picks | `f8e92a3` (hola temprano de Nearby) y `9924b2b` (D2) |
| Criptografía | Paquete `cryptography` (Dart puro). **Aún no añadido**: entra en la Fase 4 |
| Rostro | Aplazado; antes de la Fase 5 se presentan licencias de modelos candidatos |
| Sonar | Reimplementación desde la literatura en un laboratorio aislado fuera de la app; no se copia código de sonar-phones |

### Qué se hizo

1. Respaldo del WIP de `hackathon-comercio-happyface` (diff, tar de no versionados, SHA-256 de los 18 archivos) fuera del repo.
2. Worktree nuevo `hackathon-comercio-nervi` en la rama nueva; WIP aplicado y **18/18 hashes idénticos** al origen.
   El worktree happyface **no se tocó**: sigue en su rama con sus 15 cambios y los mismos hashes.
3. Commits pequeños (cada uno pasa `flutter analyze` sin avisos por separado):

| Commit | Contenido |
|---|---|
| `7f5cbfa` | Categoría SOS «desaparecido»: migración aditiva + rollback + test SQL, catálogo, protocolo |
| `7832af9` | `retirarSosNoEnviado` en la cola offline |
| `8b9b951` | BD familia cifrada v2: solicitudes de búsqueda y consentimientos |
| `0f76b58` | `features/busqueda`: aviso con campos autorizados + equivalencia con happyface |
| `0791980` | Cherry-pick de `f8e92a3` (Nearby) |

4. **`9924b2b` (D2) no se aplicó**: `indicadores.dart` lo crea el rediseño de interfaz (`9c73e4b`), que no está en esta base.
   El cherry-pick se abortó sin cambios. En esta base el defecto no existe: `EstadoUbicacion.descripcion`
   ya distingue «GPS ±m», «Última ubicación GPS · hora» y «Ubicación de referencia · sin GPS».
   D2 deberá reaplicarse cuando se reúna esta rama con el rediseño.

### Verificación

| Prueba | Resultado |
|---|---|
| `flutter analyze` en cada uno de los 5 commits | 5/5 «No issues found!» |
| `flutter analyze` en HEAD | Sin avisos |
| `flutter test` en HEAD | **+245 ~16, 0 fallos** (241 previos + 4 del arreglo de Nearby) |
| `supabase/tests/dry_run.sh` (Supabase local, transacción con ROLLBACK) | **pgTAP 86/86**, incluida `sos_desaparecido.test.sql` |
| Tests por commit intermedio | **No ejecutados** (solo analyze); los tests completos se pasaron en HEAD |
| APK | No compilado en esta fase |
| Pruebas físicas | Ninguna |
