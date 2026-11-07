export interface Ubicacion {
  lat: number;
  lng: number;
}

/** Centro del barrio demo (Parque Kennedy, Miraflores). Debe coincidir con supabase/seed.sql. */
export const UBICACION_DEMO: Ubicacion = { lat: -12.1196, lng: -77.03 };

const R = 6371000;

/** Distancia en metros entre dos puntos (haversine). */
export function distanciaM(a: Ubicacion, b: Ubicacion): number {
  const dLat = ((b.lat - a.lat) * Math.PI) / 180;
  const dLng = ((b.lng - a.lng) * Math.PI) / 180;
  const la1 = (a.lat * Math.PI) / 180;
  const la2 = (b.lat * Math.PI) / 180;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(la1) * Math.cos(la2) * Math.sin(dLng / 2) ** 2;
  return Math.round(2 * R * Math.asin(Math.sqrt(h)));
}

export function formatoDistancia(m: number | null | undefined): string {
  if (m == null) return "";
  if (m < 50) return "aquí mismo";
  if (m < 1000) return `a ${Math.round(m / 10) * 10} m`;
  return `a ${(m / 1000).toFixed(m < 10000 ? 1 : 0)} km`;
}

export function haceCuanto(iso: string): string {
  const diff = Date.now() - new Date(iso).getTime();
  const min = Math.round(diff / 60000);
  if (min < 1) return "ahora";
  if (min < 60) return `hace ${min} min`;
  const h = Math.round(min / 60);
  if (h < 24) return `hace ${h} h`;
  const d = Math.round(h / 24);
  if (d < 30) return `hace ${d} d`;
  return new Date(iso).toLocaleDateString("es-PE", { day: "numeric", month: "short" });
}

/** Pide la ubicación al navegador con timeout. */
export function pedirGPS(opts: { timeoutMs?: number; precisa?: boolean } = {}): Promise<Ubicacion> {
  return new Promise((resolve, reject) => {
    if (typeof navigator === "undefined" || !navigator.geolocation) {
      reject(new Error("Geolocalización no disponible"));
      return;
    }
    navigator.geolocation.getCurrentPosition(
      (pos) => resolve({ lat: pos.coords.latitude, lng: pos.coords.longitude }),
      (err) => reject(err),
      { enableHighAccuracy: opts.precisa ?? false, timeout: opts.timeoutMs ?? 8000, maximumAge: 60000 },
    );
  });
}

/** Enlace de WhatsApp a partir de un teléfono libre (si es peruano de 9 dígitos, agrega 51). */
export function enlaceWhatsApp(telefono: string | null | undefined, texto: string): string | null {
  if (!telefono) return null;
  let num = telefono.replace(/\D/g, "");
  if (num.length === 9) num = "51" + num;
  if (num.length < 8) return null;
  return `https://wa.me/${num}?text=${encodeURIComponent(texto)}`;
}
