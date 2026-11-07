# Ayni — economía vecinal y red de solidaridad

PWA móvil para el barrio: **Servicios de Proximidad** con *Visto Bueno Vecinal* y **Cadena de Favores**.
Cuando un moderador declara una emergencia, la app cambia a **Modo Emergencia**: tablero humanitario
geolocalizado (SOS / recursos), directorio de emergencia y grupos de apoyo, disponibles sin internet.

Plan, arquitectura y guion de demo: [`docs/PLAN-MVP-48H.md`](docs/PLAN-MVP-48H.md).

## Stack

- **Next.js 16** (App Router, Turbopack) + Tailwind 4 + shadcn/Base UI — PWA con service worker propio (`public/sw.js`).
- **Supabase**: Postgres + PostGIS (consultas por radio), Auth (sesión anónima automática; Google o correo solo para avalar/moderar), Realtime (tablero de emergencia en vivo).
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

## Estructura

```
src/app/          / (inicio), servicios, muro (favores), mapa, emergencia, p/[id], perfil, admin, bienvenida, offline
src/components/   app-provider (sesión, ubicación, red, emergencia), publicar-sheet (3 toques),
                  verificar-cuenta, lista-cercanas, mapa-leaflet, sw-register…
src/lib/          publicaciones.ts (RPC + caché + outbox), db.ts (Dexie), supabase.ts, geo.ts
supabase/         migraciones (esquema, RLS, RPC con PostGIS) + seed del barrio demo
public/sw.js      service worker: shell y estáticos en caché, fallback /offline
```
