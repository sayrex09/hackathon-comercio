# Plan + Arquitectura — MVP 48h

> Hackathon de comercio · reto "app vecinal de economía local + solidaria con modo emergencia"
> Estado: **PROPUESTA, pendiente de OK antes de codear**

---

## 0. El brief, en una página

**Reto (literal):** crear en 48 horas un aplicativo que sirva a los ciudadanos para obtener, con costos mínimos y sin necesidad de transporte mayor, productos y servicios avalados por recomendaciones de vecinos. Debe integrar mecanismos de intercambios solidarios y evolucionar en situaciones de emergencia para coordinar soporte a los vecinos.

**Módulos exigidos:**

| # | Módulo | Día a día | En emergencia |
|---|--------|-----------|---------------|
| 1 | **Servicios de Proximidad** (economía local) | Directorio de oficios del barrio (gasfitería, carpintería, electricidad, paseo de mascotas, clases, cerrajería…) validados con **"Visto Bueno Vecinal"** | Directorio de servicios y grupos de apoyo frente a situaciones críticas |
| 2 | **Cadena de Favores & Red de Solidaridad** (economía solidaria) | Muro colaborativo para resolver necesidades **sin dinero**: préstamo de herramientas, ayuda temporal, donación de materiales, intercambio de habilidades, movilidad solidaria | Tablero de ayuda humanitaria: reportes **geolocalizados** de vecinos vulnerables + sección "economía solidaria" para coordinar recursos críticos |

**Requisitos transversales (checklist del jurado):**

- [ ] Info recomendada de productos/servicios cerca de la zona de residencia
- [ ] Promover servicios y compartir recomendaciones vecinales
- [ ] Solicitar y ofrecer ayuda / intercambios solidarios
- [ ] Identificar servicios y grupos de apoyo en emergencias
- [ ] Coordinar necesidades y recursos entre vecinos en emergencias
- [ ] **Geolocalización** de servicios, recursos y necesidades
- [ ] **Tutorial** para usar la app
- [ ] **Enfoque móvil, máximo 3 clics para publicar**
- [ ] **Online y offline**
- [ ] Intuitivo y accesible para cualquier vecino

---

## 1. Concepto del producto

**Nombre de trabajo:** **Ayni** (quechua: *reciprocidad*, "hoy por ti, mañana por mí"). Alternativas: VecinApp, ManoVecina, Mi Barrio.

**Una frase:** *"Lo que necesitas está a unas cuadras: servicios avalados por tus vecinos, favores sin dinero y, cuando pasa algo, la red del barrio se activa sola."*

**Idea central que simplifica todo:** hay **una sola entidad, `publicacion`**, con un `tipo`. Servicios, recomendaciones, favores y reportes de emergencia son la misma cosa con distinto tipo. Eso da:

- un solo flujo de publicar (3 toques) para todo,
- un solo listado/mapa "cerca de ti" con filtros,
- una sola cola offline,
- y el **Modo Emergencia** es solo un *filtro + skin* sobre lo mismo, no un módulo aparte.

**Diferenciadores para el pitch:**

1. **Visto Bueno Vecinal geo-verificado**: solo puede avalar un vecino cuya ubicación está a < 3 km del servicio. No son "likes": son vecinos reales de la zona.
2. **Publicar en 3 toques, incluso sin internet**: `+` → tipo → *Publicar*. GPS automático. Sin señal, queda en cola y se envía solo al reconectar.
3. **Modo Emergencia que se activa solo**: si hay una emergencia declarada en tu radio, la app cambia a tablero rojo: SOS, recursos críticos, directorio de emergencia **precargado offline** (porque en un sismo no hay red).

---

## 2. Stack recomendado

| Capa | Elección | Por qué (en 48h) |
|------|----------|------------------|
| App | **Next.js 15 (App Router) + TypeScript + Tailwind + shadcn/ui** | Mobile-first web, deploy en minutos, componentes listos |
| PWA / offline | **Serwist** (service worker) + **Dexie** (IndexedDB) | Shell instalable en el celular, caché de datos, outbox de publicaciones |
| Backend / datos | **Supabase**: Postgres + **PostGIS**, Auth, Realtime, Storage, RLS | Geo-queries nativas, auth en 1 h, realtime para emergencias, cero servidor propio |
| Mapa | **Leaflet + react-leaflet** sobre OpenStreetMap | Gratis, sin API key, tiles cacheables |
| Geo en cliente | `navigator.geolocation` | Nativo, sin SDK |
| Contacto | Deep link WhatsApp (`wa.me/51…`) | Cero integración, es lo que el vecino ya usa |
| Deploy | Vercel (HTTPS obligatorio para GPS y SW) | Push → URL pública para el jurado |

**Alternativa B** (si no quieren Supabase): Next.js full-stack con Route Handlers + Prisma + Postgres (Neon). Cuesta ~4–6 h más (auth, realtime, PostGIS manual).

**Spring Boot + Next.js** es viable si el equipo lo domina, pero son dos deploys y más boilerplate; lo desaconsejo para 48 h salvo que el reparto del equipo lo justifique. **React Native/Expo** lo desaconsejo: la distribución (APK/Expo Go) y el offline cuestan lo mismo o más, y la PWA cubre "enfoque móvil".

---

## 3. Arquitectura

```mermaid
flowchart LR
  subgraph Celular["Celular del vecino (PWA instalada)"]
    UI["Next.js UI<br/>mobile-first"]
    SW["Service Worker (Serwist)<br/>precache shell · cache API · tiles"]
    IDB["IndexedDB (Dexie)<br/>cache cercanas · outbox · directorio emergencia"]
    GPS["Geolocation API"]
    UI <--> IDB
    UI --> GPS
    SW <--> UI
  end

  subgraph Supabase
    AUTH["Auth<br/>(anónimo + Google)"]
    PG["Postgres + PostGIS<br/>RPC publicaciones_cercanas()"]
    RT["Realtime<br/>(canal por zona de emergencia)"]
    ST["Storage (fotos, opcional)"]
  end

  SW -- "online: fetch / sync outbox" --> PG
  UI -- supabase-js --> AUTH
  UI -- supabase-js --> PG
  UI -- subscribe --> RT
  UI -. opcional .-> ST
  OSM["OpenStreetMap tiles"] --> SW
```

### 3.1 Flujo "publicar en 3 toques"

```
Toque 1  [+] (FAB, siempre visible)
Toque 2  tipo:  Ofrezco servicio · Pido un favor · Ofrezco un favor · Recomiendo   (en Modo Emergencia: Necesito ayuda · Ofrezco recurso)
         → escribir título corto (texto, no es clic). Categoría = chips opcionales. Ubicación = GPS automático con "ajustar".
Toque 3  [Publicar]
```

- Si estás dentro de una pestaña (p. ej. Muro solidario), el FAB preselecciona el tipo → **2 toques**.
- Sin conexión: `Publicar` escribe en `outbox` (IndexedDB) con `client_id` UUID, aparece en la lista con chip ⏳ *Pendiente*, y se envía en el evento `online` / al abrir la app / Background Sync donde exista. El servidor hace upsert por `client_id` (idempotente, sin duplicados).

### 3.2 Estrategia offline

| Recurso | Estrategia SW | Dónde vive |
|---------|---------------|------------|
| Shell de la app (HTML/JS/CSS, íconos) | Precache | Cache Storage |
| Listado "cerca de ti" (última respuesta) | NetworkFirst → fallback cache | Dexie `publicaciones_cache` |
| Publicaciones/avales creados offline | Outbox + sync | Dexie `outbox` |
| Directorio de emergencia (teléfonos, albergues, puntos de encuentro) | **Siempre precargado** al primer arranque | Dexie `recursos_emergencia` |
| Tiles del mapa de tu zona (radio ~3 km, zoom 14–16) | CacheFirst, máx. ~500 tiles | Cache Storage |
| Fotos | StaleWhileRevalidate | Cache Storage |

Header muestra estado: 🟢 *Conectado* / 🔴 *Sin conexión — tus publicaciones se enviarán al reconectar (2 pendientes)*. Si no hay mapa cacheado, se muestra la lista (el mapa es *nice-to-have* offline).

> Limitación conocida: iOS Safari no soporta Background Sync → se sincroniza al reabrir la app o al volver `online`. Suficiente para la demo.

### 3.3 Geolocalización

- Al onboarding se pide permiso de ubicación y se guarda `lat/lng` + radio preferido (500 m / 1 km / 3 km).
- Consulta: `rpc('publicaciones_cercanas', { lat, lng, radio_m, tipos })` → `ST_DWithin(ubicacion, punto, radio_m)` ordenado por `avales desc, distancia asc`. Devuelve `distancia_m` para mostrar "a 350 m".
- **Visto Bueno Vecinal**: el RPC `avalar()` exige `ST_DWithin(ubicacion_del_avalador, publicacion.ubicacion, 3000)`; si no, error "Solo vecinos de la zona pueden avalar".
- Privacidad: publicaciones personales (favores, reportes) se muestran con jitter de ~100 m a terceros; coordenadas exactas solo al autor y, en emergencia, a quien responde "voy en camino".

### 3.4 Modo Emergencia

- Tabla `emergencias` (centro + radio + activa). Si existe una activa que cubre tu ubicación → la app entra en **Modo Emergencia**: tema rojo, banner persistente, Inicio = *Tablero de emergencia*.
- Tablero: **SOS** (reportar situación en 3 toques: SOS → tipo → Enviar, con urgencia 1–3), **Necesitan ayuda** (reportes ordenados por urgencia + distancia; botón *Voy en camino* cambia estado a *en atención*), **Recursos disponibles** (agua, albergue, medicinas, alimentos, movilidad, herramientas), **Directorio** (Bomberos 116, SAMU 106, PNP 105, INDECI 115, Serenazgo, albergues y puntos de encuentro del seed) y **Grupos de apoyo** (brigadas / juntas vecinales).
- Realtime: suscripción al canal de la emergencia para que los reportes aparezcan sin refrescar (efecto "wow" en la demo).
- Quién la activa: perfil con `rol = moderador` desde una pantalla oculta `/admin` (para la demo). Post-hackathon: umbral de N reportes SOS en un radio la activa automáticamente.

---

## 4. Modelo de datos (Postgres + PostGIS)

```mermaid
erDiagram
  perfiles ||--o{ publicaciones : publica
  perfiles ||--o{ avales : da
  publicaciones ||--o{ avales : recibe
  publicaciones ||--o{ respuestas : tiene
  perfiles ||--o{ respuestas : escribe
  emergencias ||--o{ publicaciones : agrupa
  perfiles ||--o{ emergencias : activa

  perfiles {
    uuid id PK "= auth.users.id"
    text nombre
    text avatar_url
    text telefono "opcional, para wa.me"
    geography ubicacion "Point, última conocida"
    text barrio
    text rol "vecino | moderador"
    bool verificado
    timestamptz creado_en
  }

  publicaciones {
    uuid id PK
    uuid client_id UK "idempotencia offline"
    uuid autor_id FK
    text tipo "servicio | recomendacion | favor_pide | favor_ofrece | emergencia_reporte | emergencia_recurso"
    text categoria "gasfiteria, carpinteria, electricidad, mascotas, clases, cerrajeria, herramientas, materiales, habilidades, movilidad, ayuda_temporal, agua, albergue, medicinas, alimentos, otro"
    text titulo "<= 80"
    text descripcion
    text precio_ref "solo servicio, ej. desde S/ 30"
    text contacto "tel/whatsapp, opcional"
    geography ubicacion "Point"
    int radio_m "alcance deseado"
    text estado "activa | en_atencion | resuelta | cerrada"
    smallint urgencia "1-3, solo emergencia"
    uuid emergencia_id FK "null fuera de emergencia"
    text imagen_url
    timestamptz creado_en
    timestamptz actualizado_en
  }

  avales {
    uuid id PK
    uuid publicacion_id FK
    uuid usuario_id FK
    text comentario
    geography ubicacion_aval "para verificar que es vecino"
    timestamptz creado_en
  }

  respuestas {
    uuid id PK
    uuid publicacion_id FK
    uuid usuario_id FK
    text tipo "comentario | ofrezco_ayuda | voy_en_camino"
    text texto
    timestamptz creado_en
  }

  emergencias {
    uuid id PK
    text titulo
    text tipo "sismo | inundacion | incendio | huaico | otro"
    text descripcion
    geography centro "Point"
    int radio_m
    bool activa
    uuid creado_por FK
    timestamptz creado_en
    timestamptz cerrado_en
  }

  recursos_emergencia {
    uuid id PK
    text nombre
    text tipo "bomberos | samu | policia | indeci | serenazgo | hospital | albergue | punto_encuentro"
    text telefono
    text direccion
    geography ubicacion
    text zona
  }
```

**Restricciones clave:** `UNIQUE(avales.publicacion_id, usuario_id)` (un aval por vecino) · `UNIQUE(publicaciones.client_id)` (sync idempotente) · índices GiST en todas las columnas `geography` · RLS: todos leen, solo el autor edita/cierra, `moderador` crea/cierra emergencias.

**RPCs (SQL functions):** `publicaciones_cercanas(lat, lng, radio_m, tipos[])`, `avalar(publicacion_id, lat, lng, comentario)`, `emergencia_activa_en(lat, lng)`.

**Seed demo:** un barrio real de Lima (p. ej. Surquillo o Comas), ~25 publicaciones con avales, ~10 recursos de emergencia, 1 emergencia inactiva "Sismo 7.0 — Lima" lista para activar en la demo.

---

## 5. Pantallas (mobile-first, bottom nav de 4 pestañas + FAB)

| # | Pantalla | Qué contiene | Prioridad |
|---|----------|--------------|-----------|
| 1 | **Onboarding / Tutorial** | 3 slides: qué es Ayni · publica en 3 toques · qué pasa en emergencia. Permiso de ubicación, nombre, radio. Reutilizable desde el botón "?" | P0 |
| 2 | **Inicio — Cerca de ti** | Lista de publicaciones a < radio, chips de filtro (Servicios · Favores · Recomendaciones), selector de radio, toggle lista/mapa, banner de emergencia si aplica | P0 |
| 3 | **Mapa** | Pins por tipo (color/ícono), tu ubicación, tap → bottom sheet con resumen | P0 |
| 4 | **Publicar** (sheet) | Toque 2: 4 tarjetas grandes de tipo · formulario mínimo: título, chips de categoría, descripción opcional, foto opcional, ubicación auto con "ajustar en mapa" · botón Publicar (toque 3) | P0 |
| 5 | **Detalle de publicación** | Título, autor, distancia, "Avalado por 4 vecinos" (lista), botones: **Avalar** · **Contactar** (WhatsApp) · **Puedo ayudar** · **Marcar resuelta** (autor) | P0 |
| 6 | **Directorio de servicios** | Grid de oficios (ícono grande + nombre) → lista ordenada por avales y distancia | P0 |
| 7 | **Muro solidario** | Pestañas *Piden* / *Ofrecen*, filtros: herramientas · materiales · habilidades · movilidad · ayuda temporal | P0 |
| 8 | **Modo Emergencia — Tablero** | Header rojo con la emergencia, botón **SOS**, pestañas: Necesitan ayuda · Recursos · Directorio · Grupos de apoyo | P0 |
| 9 | **Perfil** | Mis publicaciones, mis avales, pendientes de sincronizar, zona/radio, cerrar sesión | P1 |
| 10 | **/admin** (oculta) | Activar / cerrar emergencia (centro, radio, tipo) — solo `moderador` | P1 (necesaria para la demo) |

**Accesibilidad / "cualquier vecino":** botones ≥ 48 px, texto base 18 px, contraste AA, ícono + texto siempre, español llano sin jerga, nunca más de un campo obligatorio por paso, funciona con una mano (acciones abajo).

**Auth sin fricción:** sesión **anónima automática** (Supabase anonymous sign-in) → el vecino navega y publica sin registrarse. Para **avalar** o activar emergencias se pide verificar con Google (1 toque). Esto mantiene los 3 toques desde el primer uso.

---

## 6. Plan de 48 horas

Supuesto: 2–3 devs + 1 persona de pitch/QA. Horas desde el arranque.

| Horas | Bloque | Entregable verificable |
|-------|--------|------------------------|
| 0–2 | **Setup** | Repo con Next.js + Tailwind + shadcn + PWA manifest; proyecto Supabase con PostGIS; `schema.sql` + `seed.sql` aplicados; deploy "hola mundo" en Vercel con HTTPS |
| 2–8 | **Núcleo** | Auth anónima + perfil + permiso GPS; RPC `publicaciones_cercanas`; Inicio con lista real; **Publicar en 3 toques** online; Detalle |
| 8–14 | **Módulos** | Mapa Leaflet; **Avalar** geo-verificado; Directorio por oficios; Muro solidario; WhatsApp deep link |
| 14–20 | **Offline** | Service worker + precache; Dexie cache + **outbox + sync** idempotente; indicador de conexión; directorio de emergencia precargado; prueba en modo avión en celular real |
| 20–28 | **Emergencia** | Tabla + RPC `emergencia_activa_en`; banner y tema rojo; Tablero con SOS, reportes por urgencia, recursos, directorio, grupos; Realtime; `/admin` |
| 28–34 | **Tutorial + pulido** | Onboarding 3 slides; botón "?"; accesibilidad; seed demo realista; estados vacíos y errores amables |
| 34–40 | **QA móvil** | Android Chrome + iOS Safari instalada como PWA; modo avión → publicar → reconectar; GPS real caminando; fix de bugs; deploy final |
| 40–48 | **Pitch** | Guion de demo (abajo), deck, video de respaldo (por si falla la red del evento), README con instalación y arquitectura |

**Si vamos atrasados, se recorta en este orden:** fotos → respuestas/comentarios → realtime → tiles de mapa offline → pantalla Perfil.
**Nunca se recorta:** publicar en 3 toques · outbox offline · listado geo · avales · modo emergencia básico · tutorial.

**Reparto sugerido:** Dev A = pantallas + PWA/offline · Dev B = schema, RPC, RLS, seed, realtime, admin · Dev C / PM = tutorial, datos demo, QA en celulares, pitch y video.

---

## 7. Guion de demo (4 minutos)

1. **Instalar y onboarding** (20 s): abrir URL en el celular, "Agregar a inicio", 3 slides, permiso de ubicación.
2. **Economía local** (60 s): vecina busca *gasfitero* → ve 3 a < 1 km, el primero "avalado por 7 vecinos" → *Contactar* abre WhatsApp. Intenta avalar un servicio de otro distrito → "Solo vecinos de la zona pueden avalar".
3. **3 toques** (30 s): `+` → *Ofrezco un favor* → "Presto taladro este fin de semana" → *Publicar*. Aparece en el mapa.
4. **Offline** (45 s): modo avión → `+` → *Pido un favor* → "Necesito una escalera" → *Publicar* → chip ⏳ Pendiente → quitar modo avión → se sincroniza sola y aparece en el otro celular.
5. **Emergencia** (90 s): el moderador activa "Sismo 7.0" desde `/admin` → en todos los celulares la app pasa a rojo. Vecino 1 pulsa **SOS** → "Adulto mayor atrapado, 2.º piso" → urgencia 3 → aparece en tiempo real en el celular 2 → *Voy en camino*. Vecino 3 publica "Tengo agua y espacio para 4 personas". Se muestra el directorio con Bomberos/SAMU y el albergue más cercano, **con el celular en modo avión**.
6. **Cierre** (15 s): "Hoy por ti, mañana por mí. Ayni."

---

## 8. Riesgos y mitigaciones

| Riesgo | Mitigación |
|--------|------------|
| GPS/SW requieren HTTPS en celulares | Vercel desde la hora 1; en local usar `ngrok`/túnel para probar en el teléfono |
| iOS Safari sin Background Sync | Sync en `online` + al abrir la app; probado en el bloque de QA |
| Red del evento inestable en la demo | Justamente es nuestra feature: demo offline; video de respaldo |
| RLS mal configurada bloquea escrituras | Políticas mínimas y explícitas desde el setup; tests manuales por rol en H8 |
| Mapa offline incompleto | Lista como vista principal; mapa es complemento |
| Abuso de avales | Un aval por vecino + geo-verificación + cuenta verificada para avalar |

---

## 9. Decisiones tomadas (OK del equipo, vie 6 nov)

1. **Stack:** Next.js PWA + Supabase (Postgres/PostGIS, Auth, Realtime).
2. **Nombre:** **Ayni**.
3. **Auth:** sesión anónima automática + Google solo para avalar/moderar.
4. **Equipo y plazo:** 5 integrantes (reparto por definir); entrega **domingo 7:00 pm**.
5. **Arranque:** directo a código — scaffold + schema + Publicar en 3 toques (bloques H0–H8).
