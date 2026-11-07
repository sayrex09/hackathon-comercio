# Ayni 2.0 — Fase 1: Auditoría y matriz de migración PWA → Flutter

- Fecha: 2026-11-07
- Rama: `flutter/ayni-2.0` (worktree `../hackathon-comercio-flutter`). La PWA en `main` no se modificó.
- Base auditada: commit `4241a59` (único commit de `main`, sincronizado con `origin/main`).
- Alcance de esta fase: solo inspección y documentación. No hay código Flutter todavía.

Leyenda de estado: **VERIFICADO** · **VERIFICADO PARCIALMENTE** · **PENDIENTE** · **BLOQUEADO**.

---

## 1. Confirmación de los datos del prompt contra el repositorio

| Afirmación del prompt | Estado | Evidencia |
|---|---|---|
| Existe el commit `4241a59` | VERIFICADO | `git log --oneline` → `4241a59 Ayni MVP: PWA vecinal …` |
| Stack Next.js + React + Supabase + IndexedDB + PWA | VERIFICADO | `package.json`: next 16.4.5, react 19.3.0, @supabase/supabase-js ^2.119, dexie ^4.4.7; `public/sw.js` |
| `src/lib/db.ts` con 5 tablas: publicaciones, recursos, outbox, acciones, kv | VERIFICADO | `this.version(1).stores({...})` en `src/lib/db.ts:98` |
| Compilación, lint y TypeScript correctos | VERIFICADO (re-ejecutado hoy) | `npx tsc --noEmit` → OK; `npm run lint` → OK |
| Migraciones de Supabase aplicadas correctamente | VERIFICADO | `npx supabase db reset` desde cero (2026-11-07), 2 migraciones + seed |
| Publicaciones online/offline y sincronización | VERIFICADO PARCIALMENTE | Probado E2E en navegador en la sesión anterior (fila llegó a la BD). No re-ejecutado en esta fase. Hallazgos H2–H4 abajo. |
| Validación de proximidad del Visto Bueno | VERIFICADO | RPC `avalar()` rechaza > 3 km (`AY004`) y cuentas no verificadas (`AY001`); probado en sesión anterior |
| Ciclo de declarar/cerrar emergencia | VERIFICADO | RPCs `declarar_emergencia` / `cerrar_emergencia`; migración `20261107120000` cierra reportes; consulta SQL: reportes del seed `resuelta` con emergencia `activa=f` |
| SOS en dos interacciones | VERIFICADO (sesión anterior) | `/emergencia` → `abrirPublicar("emergencia_reporte")` |
| Tiempo real de reportes | VERIFICADO (sesión anterior) | canales `emergencias` y `tablero-emergencia`; publicación `supabase_realtime` en publicaciones, respuestas, emergencias |
| Directorio offline en build de producción | VERIFICADO (sesión anterior) | Solo en `next build && next start`; en `next dev` no hidrata offline |
| "Gestionar reportes mediante moderadores" | VERIFICADO PARCIALMENTE | RLS permite al moderador editar/borrar cualquier publicación, pero `/admin` solo declara/cierra emergencias. No hay UI de moderación de reportes. |

---

## 2. Inventario de la PWA

### 2.1 Pantallas y rutas

| Ruta | Función | Datos que usa |
|---|---|---|
| `/bienvenida` | Tutorial + permiso de GPS | `kv.tutorial_visto` |
| `/` | Inicio: accesos rápidos, estado de red/emergencia | `AppProvider` |
| `/servicios` | Directorio de oficios (Servicios de Proximidad) | `listarCercanas` |
| `/muro` | Cadena de Favores (pide/ofrece) | `listarCercanas` |
| `/mapa` | Mapa Leaflet de publicaciones cercanas | `listarCercanas`, `react-leaflet` |
| `/emergencia` | Tablero SOS/recursos, directorio, grupos de apoyo | `recursosEmergencia`, canal `tablero-emergencia`, `tel:` |
| `/p/[id]` | Detalle: avales, respuestas, "Voy en camino", cambiar estado | `avalar`, `responder`, `cambiarEstado` |
| `/perfil` | Perfil, verificar cuenta, cerrar sesión | `perfiles`, `signOut` |
| `/admin` | Moderador: declarar/cerrar emergencia | `declarar_emergencia`, `cerrar_emergencia`, `signInWithPassword` |
| `/offline` | Página de respaldo del Service Worker | — |
| Componentes | `publicar-sheet` (publicar en ≤3 toques), `verificar-cuenta` (Google vía `linkIdentity`, correo vía `updateUser`), `app-shell` (barra de estado/navegación) | |

Tamaño: unas 2 175 líneas de TSX/TS de aplicación + 520 de SQL.

### 2.2 Backend Supabase (se reutiliza tal cual)

**Tablas:** `perfiles`, `emergencias`, `publicaciones`, `avales`, `respuestas`, `recursos_emergencia`. Todas con RLS activado.

**RPC:** `publicaciones_cercanas` (con jitter de ~100 m para pedidos/reportes ajenos), `publicar` (idempotente por `client_id`), `avalar` (geo-verificado, `security definer`), `emergencia_activa_en`, `recursos_cercanos`, `declarar_emergencia`, `cerrar_emergencia`, `es_moderador`, `punto`.

**Triggers:** `handle_new_user` (crea perfil, anónimo = no verificado), `handle_user_updated` (al vincular cuenta pasa a verificado), `marcar_en_atencion` ("Voy en camino" → `en_atencion`), `set_actualizado_en`.

**Realtime:** `publicaciones`, `respuestas`, `emergencias`.

**Auth:** sesión anónima automática; Google con `linkIdentity`; correo y contraseña; moderador con contraseña.

### 2.3 Almacenamiento local actual (Dexie/IndexedDB `ayni`)

| Tabla | Clave | Uso |
|---|---|---|
| `publicaciones` | `id` | Caché de `publicaciones_cercanas` + filas optimistas (`pendiente=true`, `id = client_id`) |
| `outbox` | `++seq` | Payload de `publicar()` pendiente |
| `acciones` | `++seq` | Avales y respuestas pendientes |
| `recursos` | `id` | Directorio de emergencia precargado |
| `kv` | `key` | `perfil`, `ubicacion`, `radio_m`, `tutorial_visto`, `emergencia_activa`, `ultima_lista` |

### 2.4 Sincronización actual (`src/lib/publicaciones.ts`)

- Dispara al evento `online`, al obtener sesión y cada 30 s.
- Envía primero `outbox` en orden `seq` y luego `acciones`.
- Error de red → se detiene y reintenta luego. Cualquier otro error → **descarta** el elemento.
- La emergencia se cachea en `kv.emergencia_activa`. Sin red, la app conserva el último estado conocido y **no** se pone en rojo solo por perder internet (cumple §2 del prompt).

---

## 3. Hallazgos e incompatibilidades

### H1 — La ubicación exacta se puede leer saltándose el jitter (seguridad, VERIFICADO)

`publicaciones_cercanas` desplaza ~100 m la ubicación de pedidos y reportes ajenos. Pero RLS permite `select` directo a `anon`, así que la ubicación cruda sale por REST.

Prueba contra Supabase local, con la clave anon y sin sesión:

```
GET /rest/v1/publicaciones?select=tipo,titulo,ubicacion&tipo=in.(favor_pide,emergencia_reporte)
→ 200, 3 filas favor_pide con ubicacion (WKB) exacta
GET /rest/v1/avales?select=usuario_id,ubicacion_aval
→ 200, ubicación desde la que cada vecino avaló
```

Comprobación en BD: la ubicación devuelta coincide con la real (`POINT(-77.028 -12.1191)`), sin desplazamiento.

`perfiles.ubicacion` (última ubicación conocida, la actualizan `publicar()` y `avalar()`) y `perfiles.telefono` tienen la misma política `using (true)`. La consulta devolvió `[]` solo porque tras el reset ningún perfil tiene ubicación; la política lo permite.

**Impacto para 2.0:** Ayni Encuentra y los SOS no pueden construirse sobre este modelo de lectura. **Corrección propuesta (no aplicada):** revocar `select` de columnas sensibles (`publicaciones.ubicacion`, `avales.ubicacion_aval`, `perfiles.ubicacion`, `perfiles.telefono`) a `anon` y `authenticated`, y exponerlas solo vía RPC. La PWA no lee esas columnas directamente (solo `perfiles` sin `ubicacion`), así que no debería romperse, pero hay que probarlo.

### H2 — El estado de red se toma de `navigator.onLine`, no del backend (PENDIENTE)

`navigator.onLine` es `true` con Wi-Fi sin salida a internet o con Supabase caído. El `SyncEngine` de 2.0 debe sondear el backend (p. ej. `GET /rest/v1/` o `/auth/v1/health` con timeout) y tratar la conectividad como tres estados: `online`, `sin_backend` y `offline`.

### H3 — Las respuestas offline no son idempotentes (PENDIENTE)

`publicar()` usa `client_id` único y avales usa `unique(publicacion_id, usuario_id)`. Pero `respuestas` no tiene clave de idempotencia. Si la red cae después del commit y antes de la respuesta, el reintento duplica el "Voy en camino". **Propuesta:** columna `client_id uuid unique` en `respuestas` + `on conflict do nothing`.

### H4 — Los fallos permanentes se descartan sin rastro (PENDIENTE)

Un aval rechazado (p. ej. cuenta no verificada) se borra de la cola con `console.warn`. `intentos` nunca se incrementa, no hay backoff y el usuario no se entera. El `SyncEngine` de 2.0 debe marcar `fallido` con el motivo, notificarlo y aplicar backoff exponencial.

### H5 — `cambiarEstado` no funciona offline (PENDIENTE)

Marcar "resuelta" sin red lanza un error y no se encola. En 2.0 debe ir a `acciones_pendientes`.

### H6 — No hay UI de moderación de reportes (PENDIENTE)

Ver §1.

### H7 — `publicaciones.contacto` es público para todos los tipos (a decidir)

Tiene sentido para `servicio`. Para `favor_pide` y `emergencia_reporte` expone el teléfono del vecino a cualquiera.

### H8 — Piezas exclusivas de la web

| PWA | Equivalente Flutter |
|---|---|
| Service Worker + caché de rutas | Innecesario: la app nativa ya trae su UI empaquetada |
| Dexie/IndexedDB | Drift sobre SQLite (cifrado con SQLite3MultipleCiphers) |
| `navigator.geolocation` | `geolocator` |
| `react-leaflet` | `flutter_map` (mismos tiles OSM; offline requiere caché de tiles, PENDIENTE) |
| `crypto.randomUUID()` | `uuid` (v4) |
| `linkIdentity` Google con redirect web | `supabase_flutter` + deep link (`io.ayni.app://login-callback`); hay que registrar la URL en `config.toml` y en Google Cloud |
| `tel:` | `url_launcher` |
| Realtime `postgres_changes` | Mismo API en `supabase_flutter` |

---

## 4. Matriz funcional PWA → Flutter

| # | Funcionalidad | PWA | Flutter: feature / pieza | Fase | Notas |
|---|---|---|---|---|---|
| 1 | Sesión anónima automática | ✅ | `features/auth` | 2 | `signInAnonymously()`; sesión persistida por `supabase_flutter` |
| 2 | Verificar cuenta (Google/correo) | ✅ | `features/auth` | 2 | Deep link OAuth |
| 3 | Tutorial + permiso de GPS | ✅ | `features/onboarding` | 2 | |
| 4 | Directorio de servicios | ✅ | `features/services` | 2 | RPC `publicaciones_cercanas` |
| 5 | Cadena de Favores | ✅ | `features/favors` | 2 | |
| 6 | Publicar en ≤3 toques | ✅ | `shared/widgets/publish_sheet` | 2 | |
| 7 | Detalle, avales, respuestas | ✅ | `features/community` | 2 | |
| 8 | Mapa | ✅ | `features/community/map` | 2 | `flutter_map` |
| 9 | Perfil | ✅ | `features/profile` | 2 | |
| 10 | Moderador: declarar/cerrar emergencia | ✅ | `features/emergency/admin` | 4 | |
| 11 | Caché local + outbox + acciones | ✅ (Dexie) | `core/database` (Drift) + `core/sync` | 3 | Corrige H2–H5 |
| 12 | Modo emergencia (rojo) + tablero SOS | ✅ | `features/emergency`, `features/sos` | 4 | |
| 13 | Directorio de emergencia offline | ✅ | `features/resources` | 3–4 | |
| 14 | Realtime | ✅ | `core/network/realtime` | 2/4 | |
| 15 | Moderación de reportes | ⚠️ solo RLS | `features/moderation` | 4 | Nuevo (H6) |
| 16 | Estado offline separado de emergencia | ✅ | `app/providers/connectivity` | 3 | 3 estados (H2) |
| 17 | Mi familia (privado, cifrado) | ❌ | `features/family` | 5 | Solo SQLite, nunca se sube completo |
| 18 | Ayni Encuentra (alertas + avistamientos) | ❌ | `features/missing_persons` | 5 | Requiere tablas nuevas + H1 corregido |
| 19 | Nearby P2P | 🟡 prototipo directo (paso 7.3) | `core/nearby` | 6 | Hardware físico: entre teléfonos PENDIENTE |
| 20 | MeshRelayEngine | ❌ | `core/mesh` | 7 | ≥3 teléfonos físicos |
| 21 | Notificaciones | ❌ | `features/notifications` | 8 | FCM requiere proyecto Firebase (credencial externa) |

---

## 5. Esquema local: Dexie actual → Drift (SQLite)

| Dexie (hoy) | Drift (2.0) | Cambios |
|---|---|---|
| `publicaciones` | `publicaciones_cache` | + `actualizado_en`, `sync_estado` |
| `outbox` | `outbox` | Genérico: `id`, `idempotency_key`, `operacion`, `payload_json`, `depende_de`, `intentos`, `proximo_intento_en`, `estado (pendiente/enviando/confirmado/fallido)`, `error` |
| `acciones` | `acciones_pendientes` | Se unifica en `outbox` o se mantiene separado con el mismo esquema |
| `recursos` | `recursos_emergencia` | + `descargado_en` |
| `kv` | `sincronizacion_estado` + `usuarios_locales` | La sesión va a `flutter_secure_storage`, no a SQLite |
| — | `emergencias_locales`, `reportes_sos` | Nuevas (Fase 4) |
| — | `familias`, `miembros_familia`, `contactos_emergencia`, `perfiles_busqueda` | Nuevas, solo locales (Fase 5) |
| — | `alertas_desaparicion`, `avistamientos` | Nuevas, con espejo en Supabase (Fase 5) |
| — | `mensajes_p2p`, `dispositivos_conocidos` | Nuevas (Fases 6–7) |

Reglas comunes: `id` UUID, `creado_en`, `actualizado_en` y `sync_estado` donde aplique. Clave de cifrado aleatoria de 32 bytes guardada en Keystore/Keychain vía `flutter_secure_storage`. Nunca se guardan contraseñas.

### Tablas nuevas en Supabase (propuesta; no aplicada)

- `alertas_busqueda`: `id`, `client_id unique`, `responsable_id`, campos divulgables elegidos (alias, edad aprox., descripción, zona aproximada), `estado (activa/resuelta/revocada/caducada)`, `expira_en`, `moderada`.
- `avistamientos`: `id`, `client_id unique`, `alerta_id`, `autor_id`, `ubicacion_aprox` (redondeada), `precision_m`, `observaciones`, `estado (no_confirmado/verificado/descartado)`.
- RLS: lectura de alertas activas para autenticados; avistamientos visibles solo para el responsable y los moderadores; sin columnas de ubicación exacta legibles (ver H1).
- Los datos familiares **no** se suben (decisión a confirmar, §8).

---

## 6. Dependencias evaluadas (pub.dev API, consultado el 2026-11-07)

| Paquete | Versión | Publicada | Licencia | Plataformas | Uso | Veredicto |
|---|---|---|---|---|---|---|
| supabase_flutter | 2.18.3 | 2026-10-12 | MIT | android, ios, … | Backend | ✅ |
| drift | 2.35.3 | 2026-10-23 | MIT | todas | ORM SQLite | ✅ |
| drift_flutter | 0.3.1 | 2026-07-11 | MIT | todas | Apertura de BD | ✅ |
| sqlite3 | 3.9.0 | 2026-11-05 | MIT | todas | Motor; cifrado con `hooks.user_defines.sqlite3.source: sqlite3mc` | ✅ (revisar la licencia de SQLite3MultipleCiphers) |
| sqlcipher_flutter_libs | 0.7.0+eol | 2026-02-15 | — | — | — | ❌ **EOL**: sustituido por sqlite3 3.x con hooks |
| sqlite3_flutter_libs | 0.6.0+eol | 2026-02-15 | — | — | — | ❌ **EOL** |
| flutter_riverpod | 3.5.0 | 2026-11-06 | MIT | android, ios, … | Estado | ✅ (publicada ayer: fijar versión exacta) |
| go_router | 18.1.3 | 2026-11-04 | BSD-3 | todas | Navegación | ✅ |
| geolocator | 14.1.2 | 2026-10-19 | MIT | todas | GNSS | ✅ |
| flutter_secure_storage | 11.2.0 | 2026-09-16 | BSD-3 | todas | Clave de cifrado | ✅ |
| connectivity_plus | 7.3.2 | 2026-10-01 | BSD-3 | todas | Pista de red (no basta: H2) | ✅ |
| flutter_map | 8.3.2 | 2026-08-27 | BSD-3 | todas | Mapa | ✅ |
| uuid | 4.6.0 | 2026-07-15 | MIT | todas | IDs | ✅ |
| permission_handler | 13.0.2 | 2026-09-04 | MIT | android, ios | Permisos | ✅ |
| freezed | 4.0.3 | 2026-10-17 | MIT | — | Modelos | Opcional: solo si aporta |
| cryptography | 2.9.0 | 2025-11-21 | Apache-2.0 | todas | Firma Ed25519 de mensajes P2P | ✅ (Fase 6) |
| **nearby_connections** | 4.3.0 | **2025-02-19** | BSD-2 | **solo android** | Google Nearby Connections (BLE + Wi-Fi) | ⚠️ Solo Android. Sin release desde hace ~9 meses |
| **nearby_service** | 0.2.1 | 2025-09-22 | BSD-3 | android, ios, macos | Wi-Fi Direct (Android) / Multipeer (iOS) | ⚠️ **Sin interoperabilidad Android↔iOS** (lo dice su README). No funciona en emuladores. Exige Wi-Fi encendido y permisos `ACCESS_FINE_LOCATION` / `NEARBY_WIFI_DEVICES` |
| flutter_nearby_connections | 1.1.2 | 2023-12-06 | BSD-2 | android, ios | — | ❌ Abandonado |

**Conclusiones Nearby:**

- Ningún plugin evaluado ofrece multisalto. El `MeshRelayEngine` debe ser una capa propia sobre el transporte.
- Ningún plugin conecta Android con iOS. Para mezclar plataformas haría falta BLE GATT propio (p. ej. `flutter_blue_plus` + advertising nativo), con muy poco ancho de banda. Eso es un proyecto aparte.
- **Recomendación:** `NearbyCommunicationService` como interfaz, con un primer adaptador `nearby_connections` (Android). Descubre por BLE y transfiere por Wi-Fi sin que el usuario tenga que encender nada manualmente, a diferencia de Wi-Fi Direct. El segundo adaptador, `nearby_service`, serviría para iOS↔iOS.
- La elección final de adaptador se valida en la Fase 6 con 2 Android reales.

---

## 7. Arquitectura propuesta

**Repositorio:** monorepo. La app Flutter vive en `ayni_app/` dentro de esta rama y **reutiliza `supabase/` (migraciones, seed, config) sin duplicarlo**. La PWA queda intacta en `main` como respaldo.

```text
ayni_app/lib/
  app/        router (go_router), theme (verde / rojo / offline), providers (Riverpod)
  core/       database (Drift + cifrado), security, network (salud del backend),
              sync (SyncEngine), location (LocationService), nearby (NearbyCommunicationService),
              mesh (MeshRelayEngine), errors
  features/   auth, onboarding, community, services, favors, emergency, sos,
              resources, family, missing_persons, moderation, notifications, profile
  shared/     widgets, models, utils
```

**Dos ejes de estado independientes** (corrige la confusión que el prompt prohíbe):

| | Sin emergencia | Emergencia declarada |
|---|---|---|
| **Online** | Verde | Rojo |
| **Sin backend / offline** | Verde + banda "Sin conexión · N pendientes · Nearby: sí/no" | Rojo (último estado conocido) + misma banda |

La pérdida de red nunca cambia el eje de emergencia. Solo lo cambia una respuesta del backend o un mensaje P2P `EMERGENCY_DECLARED` firmado por un moderador (Fase 6+).

**SyncEngine** (corrige H2–H5):

1. Sondea la salud real del backend.
2. Procesa el outbox en orden y respeta `depende_de` (p. ej. un aval de una publicación aún pendiente espera a que se suba).
3. Usa la clave de idempotencia en cada RPC.
4. Aplica backoff exponencial (30 s → 10 min).
5. Marca `confirmado` solo tras una respuesta válida y `fallido` con el motivo visible.
6. Al descargar del servidor, no pisa filas con `sync_estado=pendiente`.

Regla de conflicto: el estado terminal del servidor gana (`cerrada`/`resuelta`/`revocada` no se reabren); en el resto, gana el `actualizado_en` mayor.

---

## 8. Requisitos de entorno y bloqueos

| Requisito | Estado |
|---|---|
| Flutter SDK | **No instalado** (`which flutter` → no encontrado). Hace falta instalarlo en `~/development/flutter` (~1–2 GB) |
| Android SDK | Presente en `~/Android/Sdk` (platform android-37.0, build-tools 36.0.0, imagen de emulador android-37.2). **Faltan `cmdline-tools`** (`flutter doctor --android-licenses` los necesita). `ANDROID_HOME` sin definir |
| JDK | OpenJDK 21.0.12 ✅ |
| Dispositivos físicos | `adb devices` → ninguno conectado. Fase 6 necesita 2 Android y Fase 7 al menos 3 |
| iOS | **BLOQUEADO** en este equipo (Linux): hace falta macOS + Xcode + iPhone |
| Supabase remoto | No auditado. Solo se trabajó con el local; sin credenciales de nube |
| Notificaciones push | Requiere proyecto Firebase (credencial externa) |

---

## 9. Riesgo de calendario

La entrega del hackathon es el **2026-11-08 a las 19:00**, y ese mismo día se decidió presentar la PWA. Las fases 2–4 (paridad funcional + SQLite + emergencias) suponen varios días de trabajo verificado, no horas. Las fases 6–7 dependen de hardware. **Ayni 2.0 debe tratarse como trabajo posterior a la entrega.** Esta rama no toca `main` ni la demo.

## 10. Decisiones que necesitan confirmación antes de la Fase 2

1. ¿Autorizas instalar Flutter SDK + Android `cmdline-tools` en `~/development` (~2–3 GB de descarga)?
2. ¿Corregimos H1 (exposición de ubicación) ya en `main`, antes de la demo? Es una migración pequeña, pero toca la BD de la PWA.
3. ¿Confirmas que los datos de "Mi familia" se quedan **solo** en el teléfono (sin respaldo en Supabase)?
4. Adaptador Nearby inicial: ¿`nearby_connections` (Android, BLE + Wi-Fi) o `nearby_service` (Wi-Fi Direct)?
5. Identificador de la app (`applicationId`), p. ej. `pe.ayni.app`.
