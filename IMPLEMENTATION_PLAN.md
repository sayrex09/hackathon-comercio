# Plan de implementación · Rediseño v4 de Ayni

| | |
|---|---|
| **Fuente de diseño** | Figma `ayni2` (`7HrOX56jMwy5OIMkYqebcG`), página **Rediseño v4** (`128:164`) |
| **Destino** | `ayni_app/` (Flutter 3.47.9 · Dart 3.13.7), rama `flutter/ayni-2.0` (`ayni-2.0` en local) |
| **Alcance** | 11 flujos · 70 pantallas · 13 componentes · 24 variables · 7 estilos de texto. El flujo 11 (7 pantallas) se dibujó después del análisis inicial |
| **Estado** | Etapas 0 a 11 hechas, también la 8B (reconocimiento facial). Migraciones validadas, salvo la de la 11 (`20261110120000_sobres_sellados`). Falta aplicarlas en Supabase y probar en un celular real. |

## Estado de avance

Actualizado el 2026-11-10. Las secciones 1 a 8 recogen el análisis inicial, hecho sobre el commit `1df9c2f`. Esta sección y las marcas de la sección 9 indican el estado real.

| Etapa | Alcance | Estado | Commit o condición para empezar |
|---|---|---|---|
| 0 | Fundación | ✅ Hecha | `6318bea` |
| 1 | Primer uso, cuenta y ubicación | ✅ Hecha | `d6e92bb` |
| 2 | Inicio según modo y rol | ✅ Hecha | `1524e6b` |
| 3 | Moderación | ✅ Hecha | Migración validada |
| 4 | Red cercana | ✅ Hecha, sin prueba física | Falta probar Nearby entre dos teléfonos físicos |
| 5 | Servicios y Favores | ✅ Hecha | Sin pendientes |
| 6 | Publicar con plantillas | ✅ Hecha | Sin pendientes |
| 7 | SOS | ✅ Hecha | Falta probar con TalkBack y en modo avión en un celular |
| 8A | Mi familia sin rostro | ✅ Hecha | No publica teléfono: hacerlo requeriría decisión y migración (D5) |
| 8B | Reconocimiento facial | ✅ Hecha | Pedida por el usuario (deja sin efecto D2). Falta calibrar el umbral, la revisión legal y probar en un celular real |
| 9 | Modo emergencia del vecino | ✅ Hecha | Migración validada; BUG-01 sigue abierto en cada servidor hasta aplicarla |
| 10 | Perfil, mapa y pendientes | ✅ Hecha | Falta un canal de contacto real para Ayuda |
| 11 | Mensajes sin internet | ✅ Hecha, falta validar la migración y la prueba física | Pasar `validar_migraciones_limpias.sh` con `20261110120000_sobres_sellados` y probar con 3 celulares reales |

**Última verificación** (cierre de la Etapa 9): `flutter analyze` sin problemas y `flutter test` con 384 correctas, 16 omitidas (requieren Supabase local) y 0 fallidas. `validar_migraciones_limpias.sh` (2026-11-08): las 8 migraciones aplican sobre base limpia, 104 aserciones pgTAP sin fallos antes y después del ciclo down/up.

**Sin verificar:** las etapas hechas no se han ejecutado en un emulador ni en un celular real; la comparación con Figma se hizo con capturas del entorno de pruebas. Tampoco se ha pasado `supabase/tests/validar_migraciones_limpias.sh` con la migración `20261108030000_sos_desaparecido`.

**Decisiones (2026-11-08):** D1, se mantienen la pulsación de 3 s y los 5 s de cancelación. D2, la Etapa 8B queda fuera (sin efecto desde el mismo día: el usuario pidió implementarla). D3, las categorías de Figma se mapean a las existentes, sin migración. D4, se porta `AYNI1` y se hace el envío; la recepción espera a que se dibuje. D5, se parte de la categoría `desaparecido` ya integrada, y hay que consultar antes si exigiera hacer público un teléfono. D8 y D15 se aplicaron como estaba previsto. D9 cambió: en lugar de la zona, Inicio muestra el estado real de la ubicación.

### Integración con `flutter/ayni-2.0`

Esa rama había avanzado con otro rediseño («Friendly Minimalist») y con funciones nuevas. El merge `1248898` conserva v4 en lo visual y todas esas funciones: búsqueda de persona, Mi familia v2, retirar un SOS, correcciones de Nearby y TalkBack, y la categoría `desaparecido`.

Tags: `ayni-pre-rediseno-v4` (antes del merge) y `ayni-rediseno-v4-etapa-2` (después).

### Elementos provisionales

| Qué | Se resuelve en |
|---|---|
| `AyniPaleta` y `AyniMedidas` son alias de los tokens v4, y `shared/ui/componentes.dart` sigue en uso | Al migrar Buscar persona |
| Buscar persona no tiene diseño en Figma | Definir con diseño |
| Pasos 2 y 3 del tutorial y texto legal en borrador (`versionConsentimiento = '2026-11-borrador'`) | Diseño y revisión legal |

## 1. Lo que hay que saber antes de empezar

1. **El proyecto es Flutter, no web.** No hay `package.json` ni Tailwind. Los tokens van a `ThemeData` y a constantes Dart, y el enrutador es `go_router`.
2. **`AGENTS.md` se retiró en la Etapa 0.** Su bloque de Next.js venía de la antigua PWA.
3. **Figma no tiene prototipo.** Las transiciones de la sección 5 se dedujeron de los nombres, los textos y los botones, y hay que validarlas.
4. **El diseño pide cosas que el código no tiene.** La lógica actual es sólida, pero el reconocimiento facial, «Se perdió», el código SMS/QR y varios datos de pantalla no existen en Flutter ni en Supabase. La sección 8 lista las decisiones pendientes.
5. **El rediseño cambia la navegación.** Se pasa de 5 pestañas (Inicio, Mapa, Servicios, Favores, SOS) a 4 (Inicio, Mapa, Publicar, Perfil). SOS, Servicios y Favores se abren desde Inicio.

## 2. Reconocimiento del repositorio

### Stack actual

| Área | Tecnología | Archivos clave |
|---|---|---|
| Estado | `flutter_riverpod` 3.5.0 | `*_providers.dart` por feature |
| Rutas | `go_router` 18 con `StatefulShellRoute` | `lib/app/router.dart`, `lib/app/shell.dart` |
| Tema | Material 3 por semilla, dos temas (normal y emergencia) | `lib/app/theme.dart` |
| Backend | `supabase_flutter`, RPC | `supabase/migrations/` (5), con rollback y pgTAP |
| Offline | `drift` + SQLite3MC cifrado, cola y `SyncEngine` | `lib/core/db/`, `lib/core/sync/` |
| Mapa | `flutter_map` + `latlong2`, teselas OSM | `features/mapa/` |
| Red cercana | `nearby_connections`, `permission_handler` | `lib/core/nearby/` |
| Voz y enlaces | `flutter_tts` (copia local), `url_launcher` | `lib/core/accesibilidad/` |

Faltan por completo: fuente propia, SVG, QR, compartir, cámara y aprendizaje automático en el dispositivo.

### Qué se conserva, qué se adapta y qué se reescribe

| Capa | Decisión |
|---|---|
| `core/**` (db, sync, modos, nearby, ubicación, accesibilidad) | **Se conserva sin cambios**, salvo lo que indique cada etapa |
| `features/*/data`, `application`, `domain` | **Se conserva**; se amplía donde el diseño pida datos nuevos |
| `app/theme.dart`, `shell.dart`, `router.dart` | **Se reescribe** en la Etapa 0 |
| `shared/widgets/` | **Se amplía** con el sistema de diseño; `pantalla_pendiente.dart` se retira |

| Pantalla actual | Líneas | Destino |
|---|---:|---|
| `community/presentation/inicio_screen.dart` | 104 | Reescribir (flujo 2) |
| `community/presentation/widgets.dart` | 296 | Dividir: la lógica `ejecutar/avisar` se queda; `TarjetaPublicacion` pasa a `AyniCaso` |
| `community/presentation/lista_publicaciones_screen.dart` | 151 | Dividir en Servicios y Favores (flujo 5) |
| `community/presentation/publicacion_screen.dart` | 407 | Refactorizar en estados (flujo 5) |
| `community/presentation/publicar_screen.dart` | 241 | Reescribir como asistente de 3 pasos (flujo 6) |
| `community/presentation/cola_screen.dart` y `estado_sync_card.dart` | 163 + 242 | Adaptar (flujo 10) |
| `emergencia/presentation/sos_screen.dart` | 733 | Dividir: SOS (flujo 7) y tablero/recursos/directorio (flujo 9) |
| `emergencia/presentation/cerca_screen.dart` y `control_nearby.dart` | 454 + 211 | Adaptar (flujo 4) |
| `familia/presentation/familia_screen.dart` | 726 | Dividir y pasar a rutas `go_router` (flujo 8) |
| `moderacion/presentation/moderacion_screen.dart` | 244 | Dividir en 4 estados (flujo 3) |
| `auth/presentation/perfil_screen.dart` | 277 | Hub de perfil; extraer formularios (flujos 1 y 10) |
| `mapa/presentation/mapa_screen.dart` | 234 | Adaptar (flujo 10) |

### Pruebas: el principal riesgo de regresión

- `test/` e `integration_test/` usan **106 `Key` distintas** y **77 búsquedas por texto**.
- `irA()` (`test/helpers/app_prueba.dart:141`) toca pestañas por texto dentro de `NavigationBar`, y varias pruebas navegan a `Servicios`, `Favores` y `SOS`, que dejan de ser pestañas.
- **Regla del plan:** se mantienen las `Key` existentes, se conserva el widget `NavigationBar` de Material (tematizado) y se adapta `irA()` en un solo sitio.

## 3. Design tokens → Flutter

Archivo nuevo: `lib/app/tokens.dart`. El modo es único (`Claro`).

**Color (`AyniColor`)**

| Variable Figma | Hex | Variable Figma | Hex |
|---|---|---|---|
| `color/fondo` | `#FAF7F2` | `color/emergencia` | `#C62F1B` |
| `color/superficie` | `#FFFFFF` | `color/emergencia-suave` | `#FDE8E4` |
| `color/texto` | `#1A2421` | `color/aviso-suave` | `#FFF1CF` |
| `color/texto-sec` | `#56625D` | `color/aviso-texto` | `#6B4B00` |
| `color/separador` | `#E8E3DA` | `color/neutro-suave` | `#F1ECE3` |
| `color/primario` | `#0D6B5E` | `color/sobre-color` | `#FFFFFF` |
| `color/primario-suave` | `#E3F0ED` | | |

**Espacio (`AyniEspacio`):** 4, 8, 12, 16, 20, 24. **Radio (`AyniRadio`):** 8, 16, 20, 40, completo (999 → `StadiumBorder`).

**Tipografía (`AyniTexto`, Figtree)**

| Estilo | Peso | Tamaño / línea | `TextTheme` |
|---|---|---|---|
| `v4/Protagonista` | ExtraBold | 56 / 60 | `displayLarge` |
| `v4/Título` | ExtraBold | 32 / 38 | `headlineMedium` |
| `v4/Sección` | Bold | 22 / 28 | `titleLarge` |
| `v4/Cuerpo` | Regular | 18 / 26 | `bodyLarge`, `bodyMedium` |
| `v4/Cuerpo fuerte` | Bold | 18 / 26 | `titleMedium`, `labelLarge` |
| `v4/Secundario` | Regular | 16 / 22 | `bodySmall` |
| `v4/Secundario fuerte` | SemiBold | 16 / 22 | `labelMedium` |

Reglas del sistema: sin sombras ni bordes gruesos, verde para la acción principal, rojo solo para emergencia, ámbar para avisos, texto en tipo oración. Se mantienen `AyniA11y` (mínimos 18/16/48) y `AyniColors` como alias temporal hasta terminar la migración (11 archivos lo usan).

**Un solo tema.** Hoy la app cambia a un tema rojo durante una emergencia (`AyniTheme.emergencia`). En v4 el rojo solo aparece en elementos concretos, así que `app.dart` deja de alternar temas.

## 4. Componentes base

Ubicación: `lib/shared/widgets/`. Cada variante de Figma se convierte en un parámetro `enum`.

| Figma | Widget | Variantes y medidas | Base Material |
|---|---|---|---|
| V4 · Botón | `AyniBoton` | Principal, Secundario, Emergencia · alto 56, radio 16 | `FilledButton` / `OutlinedButton` |
| V4 · Etiqueta | `AyniEtiqueta` | Emergencia, Aviso, Neutral · alto 30, radio 8 | Propio |
| V4 · Segmento | `AyniSegmento` | Activo, Inactivo · alto 56, radio 16 | Propio con `Semantics(selected)` |
| V4 · Fila | `AyniFila` | Marca, Emergencia, Elegida · alto 80, mosaico 48 | `InkWell` |
| V4 · Encabezado | `AyniEncabezado` | Inicio (saludo), Interior (Volver) + Escuchar · alto 84 | Reutiliza `BotonOir` |
| V4 · Barra inferior | Tema de `NavigationBar` | 4 pestañas, indicador 56×32 | `NavigationBar` |
| V4 · Aviso | `AyniAviso` | Info, Aviso, Emergencia, Éxito · radio 16 | Propio |
| V4 · Campo | `AyniCampo` | Normal, Error (borde 2) · caja 60, radio 16 | `TextFormField` |
| V4 · Banda | `AyniBanda` | Neutro, Aviso, Éxito · alto 48, acción opcional | Propio |
| V4 · Progreso | `AyniProgreso` | Paso 1–3 | Propio |
| V4 · Caso | `AyniCaso` | Radio 20, etiqueta + botón | Sustituye a `TarjetaPublicacion` |
| V4 · Persona | `AyniPersona` | Avatar con iniciales, flecha opcional | Propio |
| `icon/*` | `AyniIcono` | 37 íconos SVG con color por token | `flutter_svg` |

**Patrones repetidos que no son componentes en Figma**, pero conviene crear como widgets:

| Patrón | Widget | Uso |
|---|---|---|
| Pantalla con Encabezado, Contenido y Pie | `AyniPantalla` | Todas |
| Lista con separadores | `AyniLista` | Flujos 1, 2, 3, 9, 10 |
| Ícono + título + texto centrados | `AyniProtagonista` | Confirmaciones y permisos |
| Fondo oscuro + hoja | `mostrarAyniHoja()` | 4 pantallas modales |
| Mosaico rojo de SOS | `AyniMosaicoSos` | Inicio, Moderación |
| Punto + estado de emergencia | `AyniEstadoEmergencia` | Flujos 2, 3, 8, 9 |
| Enlace de texto | `AyniEnlace` | Todos |
| Hoja de números oficiales | `mostrarLlamarEmergencias()` | Flujos 7 y 9 |
| Vacío y carga | `AyniVacio`, `AyniCargando` | **No dibujados en Figma**; salen de los tokens |

Los específicos de un flujo (Halo SOS, Dígitos de emparejamiento, QR, Cámara/Óvalo, Oficios, Punto de mapa, Barra de parecido) viven dentro de su feature.

**Íconos usados en los 10 flujos (37):** alert, arrow-left, book, camera, check-circle, chevron-right, clock, droplet, file, flame, hammer, heart, heart-pulse, home, info, lock, map, map-pin, message, navigation, paw, pencil, phone, plus-circle, qr-code, scissors, search, shield, siren, store, thumbs-up, user, users, volume, wifi-off, wrench, zap.

## 5. Mapa de rutas y transiciones

Reglas acordadas en el diseño: encabezado de una fila, barra inferior solo en pestañas raíz, estado de conexión solo si falta internet, Ayuda en Perfil y junto a errores, números de emergencia a dos toques.

```text
SHELL (con barra inferior)
  /                Inicio (vecino · moderadora · sin internet · emergencia · sin confirmar)
  /mapa            Mapa (con internet · lista si no hay red)
  /publicar        Publicar 1: tipo
  /perfil          Perfil

PRIMER USO (redirect si no está completo)
  /bienvenida → /tutorial → /consentimiento → /permiso-ubicacion → /
  /bienvenida → /cuenta/ingresar → /
  /cuenta/verificar   (desde Perfil, y desde «Contacto protegido»)

SOS
  / → /sos → /sos/que-pasa → /sos/estado/:clientId
      /sos/estado/:clientId → /sos/codigo/:clientId   (sin internet)
      /sos/estado/:clientId → /cerca                  (sin internet)
  Hoja: Llamar a emergencias (desde /sos, estado y tablero)

COMUNIDAD
  / → /servicios → /servicios/:categoria → /p/:id
  / → /favores → /p/:id        (si es tuyo: «Mi favor»)
  /publicar → /publicar/categoria → /publicar/plantilla → /publicar/listo
                                                        ↘ /cola (sin internet)

MODERACIÓN (rol moderador; si no, «Sin permiso»)
  /moderacion → /moderacion/declarar → /moderacion/activa → /emergencia/tablero
  Hoja: Cerrar emergencia

EMERGENCIA
  /emergencia/tablero → Hoja «¿Puedes ir ahora?» → /emergencia/camino/:id → /mapa
  /emergencia/recursos → /mapa
  /emergencia/directorio

RED CERCANA
  /cerca (activar · conectada) → /cerca/emparejar → /cerca
  /cerca/recibido/:id

FAMILIA Y ROSTRO
  /familia → /familia/nuevo
  /familia/:id → Hoja «Se perdió» → /familia/:id/sos
  /familia/:id/rostro (antes · cámara · no se ve · registrado)
  /familia/reconocer (cámara · se parece · no se parece)
  /perfil/rostro

PERFIL
  /perfil → /perfil/datos · /perfil/publicaciones · /familia · /cerca · /cola · /ayuda
```

Cambios técnicos: `routerProvider` añade `redirect` para el primer uso, `/servicios`, `/favores` y `/sos` salen del shell, y `familia_screen.dart` deja de usar `MaterialPageRoute`. El SOS nunca debe quedar bloqueado por el redirect.

## 6. Estados de UI por flujo

| Flujo | Dibujados en Figma | A definir (sin dibujo) |
|---|---|---|
| 1 Primer uso | Casilla obligatoria, campos normales | Error de clave o correo, sin internet al registrarse, GPS denegado |
| 2 Inicio | 5 variantes por modo y rol, banda Nearby | Perfil cargando |
| 3 Moderación | Normal, activa, cierre con SOS sin atender, sin permiso (42501) | Error al declarar |
| 4 Red cercana | Consentimiento, código, conectada, recibido sin verificar | Sin permisos Bluetooth, código rechazado, sin dispositivos |
| 5 Servicios y Favores | Visto bueno dado, contacto protegido, estás lejos (AY004), resuelto | Lista cargando o vacía, copia guardada sin red |
| 6 Publicar | Error de campo (AY010–AY015), publicado, en cola | Sin plantillas para una categoría |
| 7 SOS | Enviando, confirmado, guardado sin red, código | Sin sesión, sin GPS, nadie respondió |
| 8 Familia y rostro | Rostro no detectado, parecido, sin coincidencias, SOS activo | Lista vacía, cámara denegada, modelo no disponible |
| 9 Emergencia | Tablero por orden, confirmación, recursos sin red | Tablero vacío, copia antigua |
| 10 Perfil y mapa | Pendientes con prioridad, mapa sin red | Cola vacía, fallo de reintento |

**Offline.** Reutiliza lo que ya funciona: `ModoApp`, `ModoOperacion.emergenciaSinConfirmar`, `ColaOffline`, `SyncEngine`, `mapaConTilesProvider`. Perder la red nunca activa el rojo.

**Mapa.** No hace falta librería nueva. Se conserva `flutter_map`; el radio pasa a 500 m / 1 km / 3 km (subconjunto de `radiosBusqueda`). Sin red se muestra la lista guardada, como dibuja Figma.

## 7. Dependencias nuevas

| Paquete o recurso | Para qué | Cuándo | Condición |
|---|---|---|---|
| Figtree (`assets/fonts`, 4 pesos) | Tipografía; empaquetada porque la app funciona sin red. **No usar `google_fonts`** | Etapa 0 | Siempre |
| `flutter_svg` | Los 37 íconos exportados de Figma | Etapa 0 | Siempre |
| `qr_flutter` | Mostrar el QR del SOS | Etapa 7 | D4 |
| `share_plus` | «Compartir» | Etapa 7 | D4 |
| `mobile_scanner` | Escanear un QR recibido | Etapa 7 | D4; sin pantalla en Figma |
| `camera` | Vista previa y fotos del rostro | Etapa 8B | ✅ |
| ML Kit `face-detection` y LiteRT 1.4 nativos (`RostroCanal.kt`) + modelo dlib en TFLite | Detección y vector facial en el dispositivo | Etapa 8B | ✅ Los plugins de Flutter se descartaron: aplican `kotlin-android`, que rompe la compilación con AGP 9 |
| `pointycastle` 4 | Llaves P-256, sobres sellados (ECDH + HKDF + AES-GCM) y firmas ECDSA de los mensajes | Etapa 11 | ✅ Dart puro, sin código nativo |
| ML Kit `barcode-scanning` 17.3.0 nativo (`MensajesCanal.kt`) | Leer el QR de un contacto de confianza con la cámara | Etapa 11 | ✅ Modelo incluido, funciona sin red; la foto la toma `camera` y se borra |

Formularios: no hace falta librería; basta `Form` + `AyniCampo` y los validadores actuales.

## 8. Brechas y decisiones

### Decisiones que necesito de ti

| # | Tema | Situación | Recomendación |
|---|---|---|---|
| **D1** | Mecánica del SOS | Figma: toque + categoría y «se envía al tocar». Código: pulsación de **3 s** y **5 s** para cancelar, que es el criterio de aceptación de ISS-22/RF-16 en `VecinoRed_Issues_2devs.ods` | Conservar los **5 s de cancelación** en la pantalla «Enviando». Quitar la pulsación de 3 s solo si el equipo cambia RF-16 |
| **D2** | Reconocimiento facial | 8 de las 13 pantallas del flujo 8. Solo existe en la PWA (`face-api.js`), no se puede portar directo. Son datos biométricos, también de menores | **Dejarlo para el final (Etapa 8B)**, detrás de un interruptor, y con revisión legal. La Etapa 8A entrega Familia sin rostro |
| **D3** | Categorías | Figma usa categorías que el servidor rechaza: Costura y Cuidados; Compras, Arreglos, Salud, Cargar; Vida en riesgo, Médico, Casa dañada | **Mapear a las categorías existentes**, sin migración. Ejemplo: «Mi casa se dañó» → `derrumbe` |
| **D4** | Código SMS/QR | El formato `AYNI1` solo existe en la PWA. Figma dice que quien lo reciba lo verá en Ayni, pero **no hay pantalla de recepción** | Portar `AYNI1` y hacer el envío. Dibujar la recepción antes de construirla |
| **D5** | «Se perdió» | Requiere categoría nueva y que el teléfono de quien reporta sea visible para todos; hoy el servidor oculta `contacto` en reportes de emergencia | **Migración** con categoría `persona_desaparecida` y contacto público solo en ese caso, con pgTAP y rollback |

### Decisiones con valor por defecto (avísame si no estás de acuerdo)

| # | El diseño muestra | Realidad | Por defecto |
|---|---|---|---|
| D6 | «Tu SOS pasa de celular en celular» | El mesh no está conectado (`MeshRelay` no se usa fuera de `core/nearby`) | Cambiar a «Se envía a los celulares conectados» |
| D7 | «Reportar esta publicación» | No hay tabla ni RPC | Ocultar el enlace hasta tener backend |
| D8 | «Olvidé mi clave» | Sin implementación ni pantalla | Ocultar hasta diseñarlo |
| D9 | «Zona Los Pinos» | `perfiles.barrio` existe, pero `mi_perfil` no lo devuelve y no hay forma de editarlo | Omitir la línea cuando no haya dato |
| D10 | «Llega en ~8 min» | Sin datos de ETA | Mostrar «Voy en camino» y la hora de respuesta |
| D11 | «Lun a sáb, 8 a 18 h», «Cuadra 3» | No hay columnas | Mostrar solo si está en la descripción |
| D12 | Dirección «Jr. Los Cedros 120» | Solo hay coordenadas | Distancia calculada y «Ver en el mapa» |
| D13 | «¿Cuándo?» Hoy / Mañana / Esta semana | No hay columna | Añadirlo a la descripción |
| D14 | Tipos: Sismo, Incendio, Inundación, Otro | El servidor también admite `huaico` | Añadir Huaico, relevante en Perú |
| D15 | Banda roja de emergencia | Figma la quita y muestra el estado en Inicio y tablero | Seguir Figma |

### Funciones actuales sin lugar en Figma

Por defecto **se conservan**, con el nuevo estilo, para no perder capacidad:

- Reporte de emergencia con detalle y publicar recurso (`/publicar?tipo=emergencia_*`).
- Datos médicos, contactos de emergencia y perfil de búsqueda de Mi familia. Figma solo pide nombre, parentesco, edad y señas: quedarían en una sección «Más datos».
- Cambiar el radio o usar GPS en listas (`BarraUbicacion`), y búsqueda por categoría.

### Contenido y destinos que faltan en Figma

- Textos de los **pasos 2 y 3 del tutorial** (solo está dibujado el 1).
- Destinos sin dibujar: «Leer el texto completo», «Saber más» (red cercana), «Qué respondió cada celular», «Editar mis datos», «Mis publicaciones», «Ayuda», recepción de SOS por QR/SMS.

## 9. Etapas de implementación

Cada etapa termina con `flutter analyze` y `flutter test` en verde, y un commit propio en `ayni-2.0`. Tamaños relativos: S, M, L.

### Etapa 0 · Fundación (L) · ✅ Hecha

**Objetivo:** tokens, tema, layout base y componentes compartidos, con la app aún funcionando.

1. Registrar la línea base de `flutter analyze` y `flutter test` (no se ejecutaron en esta fase de análisis).
2. Exportar los 37 SVG y añadir Figtree.
3. Crear tokens, tema y widgets. Adaptar shell, rutas y `irA()`.

| Acción | Archivos |
|---|---|
| Crear | `lib/app/tokens.dart`, `lib/shared/widgets/ayni_{boton,etiqueta,segmento,fila,encabezado,aviso,campo,banda,progreso,caso,persona,icono,pantalla,lista,protagonista,hoja,mosaico_sos,estado_emergencia,enlace,vacio,cargando}.dart`, `assets/fonts/Figtree-*.ttf`, `assets/icons/*.svg`, `test/ui/sistema_diseno_test.dart` |
| Modificar | `pubspec.yaml`, `lib/app/{theme,app,shell,router}.dart`, `test/helpers/app_prueba.dart`, `test/widget_test.dart`, `test/ui/{accesibilidad,modos_ui}_test.dart` |

**Aceptación:** 4 pestañas funcionando; todas las rutas siguen accesibles; prueba de contraste AA y de toque mínimo sobre los tokens.

### Etapa 1 · Flujo 1: primer uso, cuenta y ubicación (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/onboarding/application/onboarding_providers.dart`, `features/onboarding/presentation/{bienvenida,tutorial,consentimiento,permiso_ubicacion}_screen.dart`, `features/auth/presentation/{verificar_cuenta,ingreso}_screen.dart`, `test/ui/onboarding_test.dart` |
| Modificar | `lib/app/router.dart` (redirect), `features/auth/presentation/perfil_screen.dart` (quitar `_FormularioCorreo`), `test/helpers/app_prueba.dart` (primer uso completado por defecto) |

**Reutiliza:** `sesionProvider`, `ubicacionProvider.usarGps`. **Depende de:** textos del tutorial y texto legal completo. El consentimiento se guarda con fecha y versión.

### Etapa 2 · Flujo 2: Inicio según modo y rol (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Modificar | `features/community/presentation/inicio_screen.dart` (reescritura), `features/emergencia/presentation/control_nearby.dart` (`BandaNearby` sobre `AyniBanda`), `test/ui/{modos_ui,pantallas}_test.dart` |

**Reutiliza:** `modoProvider`, `ModoApp`, `miPerfilProvider`. **Aceptación:** las 5 variantes salen de un solo `switch` y sin internet nunca se muestra rojo.

### Etapa 3 · Flujo 3: moderación (S) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/moderacion/presentation/{declarar,emergencia_activa,sin_permiso}_screen.dart` |
| Modificar | `features/moderacion/presentation/moderacion_screen.dart`, `lib/app/router.dart`, pruebas de moderación |

**Resuelto:** los contadores no están en la caché, así que se añadió el RPC `resumen_emergencia` (`20261108040000`), con rollback y pgTAP. Solo cuenta los reportes con `emergencia_id`: un SOS enviado antes de que el teléfono supiera de la emergencia no aparece en los totales.

### Etapa 4 · Flujo 4: red cercana (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/emergencia/presentation/{emparejar,sos_recibido}_screen.dart` |
| Modificar | `features/emergencia/presentation/{cerca_screen,control_nearby}.dart`, `lib/app/router.dart`, `test/ui/nearby_ui_test.dart` |

**Diferencias con Figma:** el código se muestra según el estado, sin ruta propia, porque la petición puede llegar de otro celular en cualquier momento. Se muestra el alias aleatorio en lugar de un nombre (Nearby nunca lo envía). No hay botón «Voy» en el SOS recibido, porque sin servidor no se puede responder. Se conserva el aviso de prototipo hasta hacer la prueba física.

**Riesgo:** Nearby no se ha probado entre dos teléfonos físicos. El defecto de `hola` antes de `conectado` ya está corregido en código (`0791980`), pero solo se verificó con un transporte falso; la prueba real se describe en `docs/ayni-2.0/prueba-fisica-nearby.md`. Aplica D6.

### Etapa 5 · Flujo 5: Servicios y Favores (L) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/community/presentation/{servicios,servicios_categoria,favores,mi_favor}_screen.dart`, `features/community/domain/oficios_v4.dart` (mapeo D3) |
| Modificar | `features/community/presentation/{publicacion_screen,widgets}.dart`, `lib/app/router.dart`, `test/ui/pantallas_test.dart` |
| Retirar | `features/community/presentation/lista_publicaciones_screen.dart` |

**Diferencias con Figma:** el contacto de un servicio es público, así que el aviso «Contacto protegido» no pide verificar; verificar solo hace falta para dar visto bueno (AY001), y es lo que se ofrece. Tras los seis oficios de Figma siguen las demás categorías del servidor. D7, D11 y D12 aplicadas: sin «Reportar», horario ni dirección. Mi favor muestra la hora de cada respuesta, porque no hay distancia de quien responde.

**Aceptación:** `3b`, `3c` y `3d` responden a resultados reales del servidor (AY004 para «estás lejos»), la distancia se rotula como aproximada y los filtros funcionan sin red.

### Etapa 6 · Flujo 6: publicar con plantillas (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/community/presentation/publicar/{tipo,categoria,plantilla,servicio_datos,resultado}_screen.dart`, `features/community/application/publicar_borrador.dart` |
| Modificar | `lib/app/router.dart`, `features/community/domain/plantillas.dart`, `test/ui/publicar_plantillas_test.dart` |
| Retirar | `features/community/presentation/publicar_screen.dart` |

**Diferencias con Figma:** el teléfono del servicio es opcional, porque publicar no debe exigir escribir (RNF-03); si se escribe, debe ser un celular, como pide Figma. En los demás tipos rige la regla del servidor, que admite fijos. La nota de ubicación dice lo que hace el servidor: quien ofrece ayuda ve la ubicación exacta y los tipos públicos no la ocultan. «Lo guardamos» aclara que el envío se reanuda al abrir la app, porque no hay sincronización en segundo plano. Se añaden Herramientas, Materiales, Trámites y Otra cosa, además de «Cambiar o agregar texto», para no perder funciones. Las rutas son `/publicar/nuevo`, `/publicar/nuevo/frase` y `/publicar/listo/:id`.

**Aceptación:** los errores AY010–AY015 marcan el campo correcto, el borrador se conserva y la prueba de catálogo cliente–servidor sigue pasando. Se mantiene la entrada por `?tipo=`.

### Etapa 7 · Flujo 7: SOS (L · la más crítica) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/emergencia/presentation/sos/{sos_inicio,que_pasa,estado,codigo}_screen.dart`, `shared/widgets/ayni_llamar_emergencias.dart`, `features/emergencia/domain/sos_compacto.dart` (D4), `test/core/sos_compacto_test.dart` |
| Modificar | `features/emergencia/application/sos_en_curso.dart` (D1), `lib/app/router.dart`, `pubspec.yaml`, `test/ui/sos_bloque_sabado_test.dart` |
| Retirar | `features/emergencia/presentation/sos_screen.dart` (tras la Etapa 9) |

**Diferencias con Figma:** D1 mantiene la pulsación de 3 s y los 5 s para cancelar, con «Se enviará en N s» en lugar de «se envía al tocar»; Volver durante la cuenta atrás cancela. «Tus vecinos ya pueden verlo» sustituye a «ya lo ven», porque no sabemos si alguien lo vio. La ubicación exacta la ven quienes respondan y los moderadores, no solo quien va en camino. D10: se muestra la hora de respuesta en lugar de «Llega en ~8 min». D4: el mensaje y el QR llevan texto legible además de `AYNI1`, porque aún no hay pantalla de recepción, y la ubicación va redondeada a ~100 m. Se añaden el aviso «Tu SOS sigue abierto», «Avisar por SMS a mi familia» y las categorías restantes bajo «Otra urgencia».

**Aceptación:** nunca dice «entregado» sin confirmación del servidor, sigue siendo idempotente por `client_id`, y funciona con TalkBack y en modo avión.

### Etapa 8A · Flujo 8: Mi familia sin rostro (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/familia/presentation/{mi_familia,familiar_form,familiar_ficha}_screen.dart`, `familia_widgets.dart`, `features/busqueda/presentation/{confirmar_perdido,familiar_sos_screen}.dart` |
| Modificar | `features/familia/application/familia_providers.dart`, `features/familia/data/familia_repository.dart`, `features/busqueda/application/busqueda_providers.dart`, `shared/widgets/ayni_hoja.dart`, `lib/app/router.dart`, `test/ui/familia_ui_test.dart` |
| Retirar | `features/familia/presentation/familia_screen.dart` |

**Aceptación:** solo se publica lo que muestra la hoja de confirmación, y `familia.db` sigue sin sincronizarse ni salir por Nearby.

**Diferencias con Figma:** la hoja no publica «Tu teléfono»: D5 pide preguntar antes de hacer público un teléfono, y la categoría `desaparecido` ya funciona sin él, con ayuda por respuestas en la app. Cada dato lleva una casilla y solo sale lo marcado. De un menor de 18 no se ofrece el nombre, y lo médico nunca se ofrece. La hoja avisa de que quienes respondan y los moderadores ven la ubicación exacta. «¿Es de mi familia?», «Registrar su rostro» y «Mi rostro» llegan con la Etapa 8B. Se conservan «Contactos del hogar» y «Borrar todo», que Figma no dibuja. Los datos de búsqueda y médicos van plegados en «Agregar más datos». Las pantallas que publican viven en `features/busqueda`, no en `features/familia`, para mantener la garantía de aislamiento; la ficha recibe `confirmarPerdido` desde el enrutador.

**Sin migración:** D5 se cubre con la categoría `desaparecido` (migración `20261108030000`) y `features/busqueda`.

### Etapa 8B · Flujo 8: reconocimiento facial (L) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/familia/rostro/{domain,data,application,presentation}/…` (activar, registrar, ¿es de mi familia?, verificar, mi rostro), `android/app/src/main/kotlin/pe/ayni/app/RostroCanal.kt`, `assets/models/rostro_dlib_128.tflite`, `test/familia/rostro_test.dart`, `test/ui/rostro_ui_test.dart`, `test/helpers/rostro_falso.dart`, `integration_test/rostro_dispositivo_test.dart`, `tool/rostro/*`, `docs/ayni-2.0/rostro.md` |
| Modificar | `AndroidManifest.xml` (cámara, no obligatoria), `android/app/build.gradle.kts`, `android/app/proguard-rules.pro` (ML Kit en release), `MainActivity.kt`, `pubspec.yaml`, `familia_database.dart` (v4: `muestras_rostro`, `ajustes_rostro`), `familia_repository.dart`, `mi_familia_screen.dart`, `familiar_ficha_screen.dart`, `familiar_form_screen.dart`, `perfil_screen.dart`, `router.dart`, `ayni_progreso.dart`, pruebas de migración y de aislamiento |

**Cómo:** la cámara (paquete `camera`) guarda la foto en la caché. `RostroCanal.kt` la analiza con ML Kit (modelo incluido, sin red), recorta como face-api con `useDlibAlignment` y calcula 128 números con la red de dlib que usa happyface, convertida a TFLite. La foto se borra siempre y solo se guardan los números, en la base cifrada de Mi familia. Viene apagado y se activa con consentimiento. Detalle, licencias y verificación en `docs/ayni-2.0/rostro.md`.

**Verificación:** `flutter analyze` sin problemas. `flutter test`: 476 correctas, 16 omitidas (requieren Supabase local) y 14 fallidas, todas en Inicio, el tablero y modos: las rompió el commit `30f9ef1` («version finals», Inicio en cuadrícula en todos los modos), no esta etapa. En el emulador (debug y release) el motor real detecta 6 de 6 caras y la misma persona queda a 0,30–0,31; hay un falso positivo (0,580) entre dos personas distintas. Sin probar en un celular real.

**Diferencias con Figma:** «Rostro detectado» aparece tras la primera muestra aceptada, porque no hay detección en vivo. «No es él» dice «No es esa persona». Mi rostro registrado también ofrece «Desactivar y borrar todos los rostros». En «Agregar familiar», «Registrar su rostro (opcional)» primero guarda al familiar y después abre el registro.

**Riesgo:** no hay detección de vida y el umbral 0,6 no está calibrado (en el emulador, dos personas distintas de las fotos de prueba quedaron a 0,580: falso positivo). El APK release arm64 crece ~22,5 MB (de ~19,3 a 41,8 MB). Son datos biométricos, también de menores: falta la revisión legal.

### Etapa 9 · Flujo 9: modo emergencia del vecino (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/emergencia/presentation/{tablero_screen,voy_en_camino,recursos_screen,directorio_screen}.dart`, `supabase/migrations/20261108050000_responder_exige_cuenta_verificada.sql`, su rollback y `supabase/tests/responder_verificada.test.sql`, `test/ui/tablero_test.dart` |
| Modificar | `lib/app/router.dart`, `features/mapa/presentation/mapa_screen.dart` (abrir con un destino o un filtro), `features/community/presentation/publicacion_screen.dart`, `comunidad_providers.dart`, `auth_providers.dart`, pruebas de emergencia |
| Retirar | `features/emergencia/presentation/sos_screen.dart` |

**BUG-01:** responder `ofrezco_ayuda` o `voy_en_camino` exige cuenta verificada. El servidor lo rechaza con AY020 y `publicaciones_cercanas` deja de autorizar por respuestas antiguas de cuentas sin verificar. La app avisa antes de enviar y comentar sigue abierto a todos.

**Diferencias con Figma:** no hay dirección en la base de datos, así que «Vas en camino» muestra el título del pedido y la distancia, y la ubicación exacta se ve en el mapa. «Quien pidió ayuda ya puede ver que vas» sustituye a «Don Pedro ya sabe que vas», y solo aparece cuando el servidor autoriza; antes se muestra «Aviso guardado». Los teléfonos de las tarjetas no se publican (D5). «Ver el pedido completo» da acceso al contacto. «Mis SOS» queda en el flujo de SOS y la red cercana se abre desde Perfil.

**Aceptación:** el orden «Más recientes» se calcula en el cliente (`p_orden` solo existe en `happyface`), la ubicación exacta aparece solo tras «Voy en camino», y directorio y recursos funcionan sin red.

### Etapa 10 · Flujo 10: perfil, mapa y pendientes (M) · ✅ Hecha

| Acción | Archivos |
|---|---|
| Crear | `features/auth/presentation/editar_datos_screen.dart`, `features/community/presentation/mis_publicaciones_screen.dart`, `features/ayuda/presentation/ayuda_screen.dart` |
| Modificar | `features/auth/presentation/perfil_screen.dart`, `features/community/presentation/cola_screen.dart`, `features/mapa/presentation/mapa_screen.dart`, `test/widget_test.dart`; nuevo `test/ui/perfil_mapa_test.dart` |
| Retirar | `features/community/presentation/estado_sync_card.dart`, `shared/widgets/pantalla_pendiente.dart`, alias `AyniColors` |

**Diferencias con Figma:** «Mi rostro» llega con la Etapa 8B. Pendientes dice «cuando hay internet y la app está abierta» en lugar de «aunque cierres la app», porque no hay sincronización en segundo plano, y el SOS indica la hora real del próximo intento en lugar de «cada minuto». El mapa conserva los filtros por tipo, la barra de ubicación con «Usar mi GPS» y el radio de 10 km. Ayuda solo trae preguntas frecuentes y números oficiales: Figma promete «contacto», pero el proyecto aún no tiene un canal real. Editar datos, Mis publicaciones y Ayuda no estaban dibujadas; usan los componentes v4.

### Etapa 11 · Flujo 11: mensajes sin internet (L) · ✅ Hecha, sin prueba física

| Acción | Archivos |
|---|---|
| Crear | `features/mensajes/{domain,data,application,presentation}/…` (bandeja, canal del barrio, conversación, camino del mensaje, contacto de confianza y escanear, llevar mensajes de vecinos), `core/nearby/extension_nearby.dart`, `android/app/src/main/kotlin/pe/ayni/app/MensajesCanal.kt`, `supabase/migrations/20261110120000_sobres_sellados.sql`, su rollback y `supabase/tests/sobres_sellados.test.sql`, `test/mensajes/{sobres_test,motor_mensajes_test}.dart`, `test/ui/mensajes_ui_test.dart`, `test/helpers/mensajes_falsos.dart`, `docs/ayni-2.0/mensajes.md` |
| Modificar | `core/nearby/nearby_communication_service.dart` (extensión para el protocolo v2), `core/sync/sync_engine.dart` (tareas en línea), `core/db/ayni_database.dart` (v3: identidad, contactos, mensajes, sobres, vistos y entregas), `app/app.dart`, `router.dart`, `inicio_screen.dart`, `perfil_screen.dart`, `cerca_screen.dart`, `control_nearby.dart`, `MainActivity.kt`, `build.gradle.kts`, `proguard-rules.pro`, `pubspec.yaml`, la prueba de migración, `app_prueba.dart` y `nearby_ui_test.dart` |

**Cómo:** cada teléfono tiene llaves P-256 propias en `ayni.db`. Los mensajes privados viajan en sobres sellados (ECDH + HKDF + AES-GCM) dirigidos a una etiqueta seudónima: quien los lleva no puede leerlos ni sabe quién los manda. Se reparten con «rocía y espera» (8 copias) por la misma conexión de Nearby que el SOS, siempre detrás de los SOS pendientes. «Entregado» solo aparece con el recibo firmado del destinatario. Los mensajes del barrio van firmados, sin teléfonos, hasta 7 saltos y 6 horas. Con internet, los sobres pasan por un buzón de Supabase que solo guarda bytes opacos. Los contactos se agregan en persona, con QR o con el código de 12 cifras. Detalle en `docs/ayni-2.0/mensajes.md`.

**Verificación:** `flutter analyze` sin problemas. `flutter test`: 514 correctas, 16 omitidas (requieren Supabase local) y 14 fallidas. Son las mismas 14 que rompió `30f9ef1`: una ejecución sobre `c805142` da exactamente esa lista. Pasan las pruebas del flujo: dominio, motor con radio simulada entre varios celulares, interfaz y migración v2 → v3. El APK debug arm64 compila. Falta pasar `validar_migraciones_limpias.sh` con la migración nueva y probar entre celulares reales.

**Diferencias con Figma:** «Canal de Los Pinos» se llama «Canal del barrio», porque la app no conoce el nombre del barrio. «Lo vieron 12 vecinos» dice «Lo recibieron N celulares», porque solo se cuenta lo confirmado. Los mensajes del barrio no se suben a internet (serían públicos y sin moderación), así que «Todo al día» no muestra «2 mensajes subidos». No hay grupos: «Familia Quispe» de la bandeja sería una conversación de grupo, y cada contacto de confianza es una persona. La banda de estado reutiliza la de la red cercana. El aviso de la red cercana ya no dice que nada salta de celular en celular: ahora explica que el SOS no se reenvía y los mensajes sí.

**Riesgo:** solo funciona con la app abierta. La etiqueta que un celular dice tener no se verifica, así que un impostor podría hacer que los portadores suelten sus copias; el autor guarda la suya hasta el recibo. En el buzón, quien conozca una etiqueta puede borrar los sobres pendientes de esa persona, aunque no leerlos. El canal del barrio no tiene moderación; lo frena el límite por minuto de la red cercana. El APK crece por el modelo de ML Kit para QR, sin medir en release.

### Orden y dependencias

```text
Etapa 0 ──► 1 ──► 2 ──► 3 ──► 4 ──► 5 ──► 6 ──► 7 ──► 8A ──► 9 ──► 10
                                                  └──► 8B ✅
                              └──► 11 ✅
```

Después de la Etapa 0 casi todas pueden adelantarse. Hay dos dependencias reales: la hoja de números de emergencia se crea en la 7 y la usa la 9, y retirar `sos_screen.dart` exige tener hechas la 7 y la 9. La 11 se apoya en la red cercana de la 4. Si lo prioritario es una demo, recomiendo el orden **0 → 2 → 7 → 9**.

## 10. Verificación y criterios comunes

- **Cada etapa:** `flutter analyze` limpio, `flutter test` en verde y comparación visual con el frame de Figma en un emulador.
- **Accesibilidad:** letra ≥ 16, controles ≥ 48, contraste AA, `Semantics` en controles propios y «Escuchar» operativo. Con letra grande del sistema las pantallas deben hacer scroll, no cortarse.
- **Modo avión:** todo flujo con estado offline se comprueba con red real apagada.
- **Backend:** toda migración lleva rollback y pgTAP, y pasa `supabase/tests/validar_migraciones_limpias.sh`.
- **Privacidad:** no se relajan las reglas de ubicación aproximada ni de `contacto` salvo la excepción aprobada en D5.
- **Figma:** cada etapa baja el detalle solo de sus pantallas, para respetar el límite de llamadas MCP del plan Starter.
