/* Ayni · service worker (sin bundler: funciona igual con Turbopack o Webpack)
 *
 * - Shell de la app (rutas) : NetworkFirst  → fallback a caché → /offline
 * - /_next/static/*         : CacheFirst    (nombres con hash, inmutables)
 * - Tiles de OpenStreetMap  : CacheFirst    (máx. 600 tiles, para el mapa de tu zona)
 * - /models/face/*         : precaché al instalar (reconocimiento facial offline) + CacheFirst
 * - Supabase REST/RPC       : no se cachea aquí; la app usa IndexedDB (Dexie) como caché y cola.
 */
const VERSION = "ayni-v3";
// registrado como /sw.js?dev=1 desde `next dev`
const DEV = new URL(self.location.href).searchParams.has("dev");
const SHELL = `${VERSION}-shell`;
const STATIC = `${VERSION}-static`;
const TILES = `${VERSION}-tiles`;
const MODELOS = `${VERSION}-modelos`;
const MODELOS_URLS = [
  "tiny_face_detector_model-weights_manifest.json",
  "tiny_face_detector_model.bin",
  "face_landmark_68_tiny_model-weights_manifest.json",
  "face_landmark_68_tiny_model.bin",
  "face_recognition_model-weights_manifest.json",
  "face_recognition_model.bin",
].map((f) => `/models/face/${f}`);
const RUTAS = ["/", "/mapa", "/servicios", "/muro", "/emergencia", "/perfil", "/familia", "/rostro", "/bienvenida", "/offline", "/manifest.webmanifest"];

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches
      .open(SHELL)
      .then((c) => Promise.allSettled(RUTAS.map((r) => c.add(new Request(r, { cache: "reload" })))))
      .then(() => self.skipWaiting()),
  );
  // modelos (~6,4 MB): en segundo plano, sin bloquear la instalación
  event.waitUntil(caches.open(MODELOS).then((c) => Promise.allSettled(MODELOS_URLS.map((u) => c.add(u)))));
});

self.addEventListener("activate", (event) => {
  event.waitUntil(
    caches
      .keys()
      .then((keys) => Promise.all(keys.filter((k) => !k.startsWith(VERSION)).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

async function networkFirst(req, cacheName, fallbackUrl) {
  const cache = await caches.open(cacheName);
  try {
    const res = await fetch(req);
    if (res && res.ok) cache.put(req, res.clone());
    return res;
  } catch {
    const hit = await cache.match(req, { ignoreSearch: true });
    if (hit) return hit;
    if (fallbackUrl) {
      const fb = await cache.match(fallbackUrl);
      if (fb) return fb;
    }
    return new Response("Sin conexión", { status: 503, headers: { "Content-Type": "text/plain; charset=utf-8" } });
  }
}

async function cacheFirst(req, cacheName, maxEntries) {
  const cache = await caches.open(cacheName);
  const hit = await cache.match(req);
  if (hit) return hit;
  const res = await fetch(req);
  if (res && (res.ok || res.type === "opaque")) {
    cache.put(req, res.clone());
    if (maxEntries) recortar(cache, maxEntries);
  }
  return res;
}

async function recortar(cache, max) {
  const keys = await cache.keys();
  if (keys.length > max) await Promise.all(keys.slice(0, keys.length - max).map((k) => cache.delete(k)));
}

self.addEventListener("fetch", (event) => {
  const req = event.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);

  // Navegaciones (HTML de la app)
  if (req.mode === "navigate") {
    event.respondWith(networkFirst(req, SHELL, "/offline"));
    return;
  }

  if (url.origin === self.location.origin) {
    if (url.pathname.startsWith("/models/face/")) {
      event.respondWith(cacheFirst(req, MODELOS));
      return;
    }
    if (url.pathname.startsWith("/_next/static/") || url.pathname.startsWith("/icons/")) {
      // en dev (next dev / Turbopack) los chunks NO llevan hash: cache-first congelaría el código
      event.respondWith(DEV ? networkFirst(req, STATIC) : cacheFirst(req, STATIC));
      return;
    }
    // RSC payloads / otros GET del mismo origen: network first con caché
    if (url.pathname.startsWith("/_next/") || url.searchParams.has("_rsc")) {
      event.respondWith(networkFirst(req, SHELL));
      return;
    }
    return;
  }

  // Tiles del mapa
  if (/tile\.openstreetmap\.org$/.test(url.hostname)) {
    event.respondWith(cacheFirst(req, TILES, 600));
    return;
  }

  // Fuentes de Google u otros estáticos de terceros
  if (/fonts\.(googleapis|gstatic)\.com$/.test(url.hostname)) {
    event.respondWith(cacheFirst(req, STATIC));
  }
});

self.addEventListener("message", (event) => {
  if (event.data === "SKIP_WAITING") self.skipWaiting();
});
