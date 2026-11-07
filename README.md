# Ayni — economía vecinal y red de solidaridad

PWA móvil para el barrio: **Servicios de Proximidad** con *Visto Bueno Vecinal* y **Cadena de Favores**.
Cuando un moderador declara una emergencia, la app cambia a **Modo Emergencia**: tablero humanitario
geolocalizado (SOS / recursos), directorio de emergencia y grupos de apoyo, disponibles sin internet.

Plan, arquitectura y guion de demo: [`docs/PLAN-MVP-48H.md`](docs/PLAN-MVP-48H.md).

## Stack

- **Next.js 16** (App Router, Turbopack) + Tailwind 4 + shadcn/Base UI — PWA con service worker propio (`public/sw.js`).
- **Supabase**: Postgres + PostGIS (consultas por radio), Auth (sesión anónima automática; Google o correo solo para avalar/moderar), Realtime (tablero de emergencia en vivo).
- **Reconocimiento facial local** (`@vladmandic/face-api`, TensorFlow.js): embeddings de 128 números, 100 % en el navegador (ver sección abajo).
- **Dexie / IndexedDB** (`ayni`): caché de publicaciones, directorio de emergencia y cola *outbox* para publicar/avalar/responder sin red.

## Arranque local

Requisitos: Node 20+, Docker.

```bash
npm install
npx supabase start -x studio,imgproxy,inbucket,edge-runtime,logflare,vector,supavisor,mailpit
npx supabase db reset            # migraciones + supabase/seed.sql (barrio demo en Miraflores)
cp .env.example .env.local       # URL + publishable key de `npx supabase status`
```

- **Desarrollo:** `npm run dev` → http://localhost:3000
- **Demo / pruebas offline:** `npm run build && npm start` (o `npx next start --port 3001`).

> ⚠️ **El offline se prueba de verdad solo en el build de producción.** En `next dev` el service worker
> se activa con `NEXT_PUBLIC_SW_DEV=1` (usa *network-first* para no servir código viejo) y la cola offline
> funciona si la página ya estaba cargada, pero **recargar sin red no hidrata** (runtime de desarrollo de
> Turbopack). Con `next start` la app recarga sin red, mantiene el modo emergencia y muestra el
> directorio desde IndexedDB.

Migraciones nuevas: `npx supabase migration new <nombre>` y luego `npx supabase migration up`.

### Cuentas del seed (solo local)

Las crea `supabase/seed.sql`, donde también está la contraseña. `moderador@ayni.pe` tiene rol **moderador**
(panel `/admin`: declarar y cerrar emergencias). El resto (`maria@`, `jose@`, `ana@`…) son vecinos con avales.
Cualquier visitante entra como vecino anónimo; para avalar debe verificar su cuenta (Google o correo).

## Qué está verificado (navegador real, 390×844, Supabase local)

| Flujo | Resultado |
|---|---|
| Tutorial de 3 pasos y permiso de ubicación | ✅ |
| Publicar un favor en 3 toques (online) | ✅ |
| Publicar offline → chip "Pendiente de enviar" → se sincroniza al volver la red | ✅ (confirmado en BD) |
| Avalar siendo anónimo → hoja "Verifica que eres vecino" → aval | ✅ |
| Aval desde ~10 km → rechazado en servidor ("Solo vecinos de la zona") | ✅ |
| Moderador declara emergencia → banner rojo para todos | ✅ |
| SOS de vecino anónimo en 2 toques + título | ✅ |
| "Voy en camino" desde otro celular → "En atención" en tiempo real en el primero | ✅ |
| Directorio y grupos de emergencia sin red (build de producción) | ✅ |
| Moderador cierra emergencia → la app vuelve a modo normal y el tablero se archiva | ✅ |
| `tsc --noEmit`, `npm run lint`, `next build` | ✅ |

**Sin verificar:** login con Google (requiere credenciales OAuth del proyecto), instalación como app en un
celular físico, despliegue en Supabase cloud / Vercel.

## Prueba de reconocimiento facial (`/rostro`, experimental)

Se accede desde **Perfil → Prueba de reconocimiento facial**.

- **Cómo funciona:** el detector TinyFace encuentra el rostro, la red de reconocimiento (estilo FaceNet/dlib)
  lo convierte en un **vector de 128 dimensiones** y se compara con los guardados por **distancia euclidiana**
  (umbral `0.6`, en `src/lib/rostro.ts`; también se muestra la similitud coseno). Registrar toma 3 muestras.
- **Privacidad:** los vectores **nunca salen del celular**. Se guardan solo en IndexedDB (`kv`, clave `rostro_prueba`);
  no hay columna, tabla ni endpoint en Supabase para ellos. El botón **Borrar** los elimina.
- **Offline:** el service worker precachea `/rostro` y los modelos de `public/models/face/` (~6,4 MB) al instalarse
  (cache `ayni-v3-modelos`), y el JS de la pantalla/TensorFlow se cachea la primera vez que se abre `/rostro`
  con red. Después, registrar y verificar funcionan en modo avión. La cámara requiere HTTPS o `localhost`.
- **Limitaciones:** no hay detección de vida (una foto impresa o en pantalla podría engañarlo), un solo perfil por
  dispositivo y no está conectado al flujo de verificación/avales. Es una prueba, no un control de seguridad.
- **Estado de verificación:** compila (`tsc`, `eslint`). La prueba con cámara real la hace el titular del rostro:
  `npm run build && npm start`, abrir `/rostro` con red, **Registrar mi rostro**, **Verificar** (debe dar "Coincide"),
  activar modo avión, recargar y repetir. Verificado el 7-nov-2026 en Chromium (`next start`, cámara real del titular): registrar 3 muestras → "Coincide" (L2 0.282, coseno 0.980); con la red cortada, recargar y verificar → "Coincide" (L2 0.335, coseno 0.971). Página y modelos cargan desde caché. Sin probar: falsos positivos con otras personas, mala iluminación y celulares físicos.

## Mi carga familiar (Perfil) y modo offline automático

- **Carga familiar:** en **Perfil → Mi carga familiar** se registran hijos o familiares (nombre, parentesco, edad, señas y, opcional,
  el rostro con la cámara en `/familia`). Todo —datos, miniatura y vectores faciales— queda **solo en IndexedDB** (`familia`).
- **Si alguien se pierde:** `🆘 Se perdió` → `Confirmar SOS` (2 toques). Publica un SOS de *vida en riesgo*, categoría
  **Persona desaparecida**, que aparece en **Emergencias → Necesitan ayuda** (con o sin emergencia declarada, radio ≥ 3 km).
  **No lleva foto ni vector**: solo nombre, edad, señas y tu teléfono. `✅ Ya apareció` cierra el SOS; sin red se encola y se aplica al reconectar.
- **Unido al reconocimiento facial:** en `/rostro`, **¿Es de mi familia?** compara el rostro de la cámara contra los vectores de tu carga
  familiar (distancia < 0.6) y dice a quién se parece, con la distancia. Útil en albergues y puntos de encuentro; la comparación es local.
- **Modo offline automático:** la app no espera al aviso del navegador. Sondea al servidor cada 8 s y, tras 2 fallos (o al evento `offline`),
  muestra el banner **📵 Modo sin conexión** con atajos al directorio y a Mi familia; todo lo que se publique queda en la cola y se envía solo
  (con aviso) cuando vuelve la señal. Si el servidor es inalcanzable aunque haya Wi-Fi, también pasa a offline.
- **Pruebas masivas:** `node scripts/prueba-masiva.mjs` (requiere Supabase local).
  - Emparejamiento *sintético* con 15 000 familiares / 45 000 vectores: p99 ≈ 27 ms, 100 % de aciertos y 0 % de falsos positivos
    (mide lógica y rendimiento, **no** la precisión real del modelo facial).
  - Servidor: 20 usuarios anónimos, 200 SOS "desaparecido" enviados 3 veces cada uno en paralelo (600 envíos): 0 errores,
    200 filas únicas (idempotencia por `client_id`), visibles en el tablero y cierre por `client_id` solo del autor.
  - Navegador real (Chromium + cámara): alta de familiar con rostro, corte de red → banner automático, 6 SOS creados offline,
    reconexión → los 6 sincronizados, "Ya apareció" cierra el SOS, "¿Es de mi familia?" → coincide (distancia 0.410).
- **Limitaciones:** sin foto en el SOS público (decisión de privacidad), el rostro del familiar solo puede reconocerse en *este* celular,
  la detección de caída es por conectividad (no por sismo), y sin detección de vida.

## SOS: más reciente primero y red cercana (sin internet)

- **Orden:** en Emergencias (Necesitan ayuda y Recursos) lo **último que se reportó va primero** (`p_orden = 'recientes'` en la RPC
  `publicaciones_cercanas`, migración `20261107180000_sos_mas_recientes.sql`). El resto de listas conserva el orden por relevancia.
- **SOS compacto en base64:** cada SOS viaja como `AYNI1.<base64url>` (`src/lib/sos-codec.ts`): trama binaria empaquetada (UUID en 16 B,
  coordenadas en int32, fecha en uint32, 1 B urgencia+categoría, título/descripción/contacto con longitud, CRC16). Promedio **137
  caracteres (máx. 272)**, 55 % menos que el JSON equivalente; cabe en un SMS o un QR. Base64 solo hace que sea texto; el ahorro viene del empaquetado.
- **Sin servidor:** al publicar un SOS (o un recurso) también se difunde por la red cercana (`src/lib/red-cercana.ts`): dedupe por id,
  6 saltos máximo (TTL), solo SOS de las últimas 48 h y con CRC válido. Los recibidos aparecen en la lista con la marca
  **📡 Red cercana · sin verificar**, se retransmiten y se entregan a cada celular nuevo que se conecta (store-and-forward).
- **Nearby (Capacitor):** la app Android (`android/`, id `pe.ayni.vecinal`) empaqueta la web y trae el plugin
  `AyniNearbyPlugin.java` sobre **Google Nearby Connections** (`play-services-nearby`, estrategia `P2P_CLUSTER`: Bluetooth + Wi-Fi Direct + hotspot).
  Cada celular anuncia y descubre a la vez, acepta solo las conexiones de otros Ayni y manda los SOS como bytes. La malla (dedupe, TTL, reenvío)
  está en la web, el plugin solo es el transporte. Nearby **se enciende solo** cuando se cae el internet o hay una emergencia activa (y se apaga al
  normalizarse, para cuidar la batería); en Emergencias hay un botón para activarlo a mano. No hay copiar/pegar códigos.
- **Compilar e instalar la app Android:** requiere **JDK 21** (Capacitor 8 no compila con 17 ni con 25) y Android SDK (compileSdk 36; `android/local.properties` con `sdk.dir=…`) y un celular con Google Play Services.
  1. Apunta la app a un Supabase alcanzable desde el celular: `NEXT_PUBLIC_SUPABASE_URL=http://<IP-de-tu-PC>:54321` (o la URL https de Supabase cloud) y la misma publishable key.
  2. `npm run build:app` (exporta la web estática con `CAP_BUILD=1` y hace `cap sync`) y luego `npm run android` (abre Android Studio) → *Run* en el celular.
  3. La web exportada usa `/p?id=…` para el detalle y `trailingSlash`; en el navegador sigue siendo la PWA normal (`npm run build && npm start`).
  La primera vez Android pide permisos de Bluetooth / dispositivos cercanos (y ubicación en Android ≤ 12).
- **Pruebas:** `node scripts/prueba-masiva.mjs` incluye 20 000 SOS (ida y vuelta con unicode), corrupción de 1 carácter (ninguna se acepta con datos
  distintos), 20 000 entradas basura (sin excepciones), malla simulada de 400 celulares (100 % de alcance, 0 duplicados) y orden por recencia en el servidor.
  En navegador se probó el lado web contra una **capa nativa simulada** (el `native-bridge.js` real de Capacitor + un `androidBridge` falso): 4 celulares
  sin internet en cadena A—B—C—D (A y C no se ven): Nearby se enciende solo, el SOS de A llega a C pasando por B (2 saltos), B retransmite sin bucles y D,
  que se une después, lo recibe por reenvío al conectarse.
- **Compilado, sin probar en celulares:** el plugin Java **compila** contra las APIs reales de Capacitor y Nearby (`./gradlew assembleDebug` → `app-debug.apk`),
  pero Nearby necesita celulares físicos con Bluetooth y aún no se ha probado en 2 o más teléfonos reales. También sin probar: cámara y GPS dentro del WebView de Android.
- **Límites:** los SOS recibidos por la red **no están firmados** (cualquiera podría fabricar uno); un SOS resuelto sigue circulando hasta que vence
  (48 h); Android puede detener Nearby con la app en segundo plano (falta un servicio en primer plano); solo Android (iOS no tiene Nearby Connections).

## Estructura

```
src/app/          / (inicio), rostro (prueba facial), familia (carga familiar), servicios, muro (favores), mapa, emergencia, p (detalle: /p?id=…), perfil, admin, bienvenida, offline
src/components/   app-provider (sesión, ubicación, red, emergencia), publicar-sheet (3 toques),
                  verificar-cuenta, lista-cercanas, mapa-leaflet, sw-register…
src/lib/          sos-codec.ts + red-cercana.ts (SOS base64 / malla Nearby), familia.ts + vectores.ts (carga familiar, matemática de vectores), rostro.ts (embeddings faciales locales), publicaciones.ts (RPC + caché + outbox), db.ts (Dexie), supabase.ts, geo.ts
supabase/         migraciones (esquema, RLS, RPC con PostGIS) + seed del barrio demo
android/          app Android (Capacitor) + plugin Nearby (AyniNearbyPlugin.java)
public/sw.js      service worker: shell y estáticos en caché, fallback /offline
```
