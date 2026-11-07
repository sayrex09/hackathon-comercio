// Formato compacto de SOS para compartir sin servidor (Nearby/Bluetooth/hotspot, QR, "compartir").
// Sin dependencias: se prueba en masa desde Node. Binario empaquetado + base64url (≈ 40-60 % menos que JSON).
//
// Trama (big-endian):
//  0      versión (1)
//  1      flags  bit0 = tiene contacto, bit1 = tiene descripción, bit2 = es recurso (si no, es reporte)
//  2..17  UUID (client_id) en 16 bytes
//  18..21 lat  · int32 (grados × 1e6)
//  22..25 lng  · int32
//  26..29 creado_en · uint32 (segundos unix)
//  30     urgencia (2 bits, 1-3) << 6 | índice de categoría (6 bits)
//  31     ttl (saltos que aún puede dar)
//  32     len título (≤ 80 B) + título utf8
//  ...    [len contacto (≤ 20 B) + contacto]   si flag0
//  ...    [len descripción (≤ 120 B) + texto]  si flag1
//  último 2 bytes: CRC16-CCITT de todo lo anterior
// Texto final: "AYNI1." + base64url(trama)

export const PREFIJO = "AYNI1.";
export const TTL_INICIAL = 6;

export const CATEGORIAS_SOS = [
  "otro", "desaparecido", "herido", "atrapado", "adulto_mayor", "sin_agua", "sin_alimentos", "derrumbe",
  "agua", "albergue", "medicinas", "alimentos", "movilidad", "herramientas",
] as const;

export interface SOSCompacto {
  id: string; // UUID (client_id)
  tipo: "emergencia_reporte" | "emergencia_recurso";
  categoria: string;
  urgencia: 1 | 2 | 3;
  lat: number;
  lng: number;
  creado_en: number; // segundos unix
  titulo: string;
  descripcion: string | null;
  contacto: string | null;
  ttl: number;
}

const enc = new TextEncoder();
const dec = new TextDecoder("utf-8", { fatal: true });

function recortarBytes(s: string, max: number): Uint8Array {
  let b = enc.encode(s.trim());
  if (b.length <= max) return b;
  b = b.slice(0, max);
  while (b.length && (b[b.length - 1] & 0xc0) === 0x80) b = b.slice(0, -1); // no cortar a mitad de un carácter
  if (b.length && b[b.length - 1] >= 0xc0) b = b.slice(0, -1);
  return b;
}

function crc16(b: Uint8Array): number {
  let crc = 0xffff;
  for (const x of b) {
    crc ^= x << 8;
    for (let i = 0; i < 8; i++) crc = crc & 0x8000 ? ((crc << 1) ^ 0x1021) & 0xffff : (crc << 1) & 0xffff;
  }
  return crc;
}

function uuidABytes(u: string): Uint8Array {
  const h = u.replace(/-/g, "");
  if (!/^[0-9a-f]{32}$/i.test(h)) throw new Error("UUID inválido");
  return Uint8Array.from(h.match(/../g)!.map((x) => parseInt(x, 16)));
}
function bytesAUuid(b: Uint8Array): string {
  const h = Array.from(b, (x) => x.toString(16).padStart(2, "0")).join("");
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-${h.slice(12, 16)}-${h.slice(16, 20)}-${h.slice(20)}`;
}

const b64u = (b: Uint8Array) => btoa(String.fromCharCode(...b)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
function deB64u(s: string): Uint8Array {
  const t = s.replace(/-/g, "+").replace(/_/g, "/");
  const bin = atob(t + "=".repeat((4 - (t.length % 4)) % 4));
  return Uint8Array.from(bin, (c) => c.charCodeAt(0));
}

export function empaquetarSOS(s: SOSCompacto): string {
  const titulo = recortarBytes(s.titulo, 80);
  const contacto = s.contacto ? recortarBytes(s.contacto, 20) : null;
  const desc = s.descripcion ? recortarBytes(s.descripcion, 120) : null;
  const cat = Math.max(0, CATEGORIAS_SOS.indexOf(s.categoria as (typeof CATEGORIAS_SOS)[number]));
  const partes: number[] = [];
  const u32 = (n: number) => partes.push((n >>> 24) & 255, (n >>> 16) & 255, (n >>> 8) & 255, n & 255);
  partes.push(1, (contacto ? 1 : 0) | (desc ? 2 : 0) | (s.tipo === "emergencia_recurso" ? 4 : 0));
  partes.push(...uuidABytes(s.id));
  u32(Math.round(s.lat * 1e6) | 0);
  u32(Math.round(s.lng * 1e6) | 0);
  u32(Math.floor(s.creado_en));
  partes.push(((s.urgencia & 3) << 6) | (cat & 63), Math.max(0, Math.min(255, s.ttl)));
  partes.push(titulo.length, ...titulo);
  if (contacto) partes.push(contacto.length, ...contacto);
  if (desc) partes.push(desc.length, ...desc);
  const cuerpo = Uint8Array.from(partes);
  const c = crc16(cuerpo);
  const out = new Uint8Array(cuerpo.length + 2);
  out.set(cuerpo);
  out[cuerpo.length] = c >> 8;
  out[cuerpo.length + 1] = c & 255;
  return PREFIJO + b64u(out);
}

/** Devuelve el SOS o null si el texto no es una trama válida (formato, CRC o rangos). Nunca lanza. */
export function desempaquetarSOS(texto: string): SOSCompacto | null {
  try {
    const m = texto.match(/AYNI1\.([A-Za-z0-9_-]+)/);
    if (!m) return null;
    const b = deB64u(m[1]);
    if (b.length < 34 || b[0] !== 1) return null;
    const cuerpo = b.slice(0, -2);
    if (crc16(cuerpo) !== ((b[b.length - 2] << 8) | b[b.length - 1])) return null;
    const flags = b[1];
    const i32 = (o: number) => (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3];
    const lat = i32(18) / 1e6, lng = i32(22) / 1e6;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    const urg = b[30] >> 6;
    if (urg < 1 || urg > 3) return null;
    let o = 32;
    const leer = (max: number) => {
      const n = b[o++];
      if (n > max || o + n > cuerpo.length) throw new Error("longitud");
      const t = dec.decode(b.slice(o, o + n));
      o += n;
      return t;
    };
    const titulo = leer(80);
    if (titulo.length < 3) return null;
    const contacto = flags & 1 ? leer(20) : null;
    const descripcion = flags & 2 ? leer(120) : null;
    if (o !== cuerpo.length) return null;
    return {
      id: bytesAUuid(b.slice(2, 18)),
      tipo: flags & 4 ? "emergencia_recurso" : "emergencia_reporte",
      categoria: CATEGORIAS_SOS[b[30] & 63] ?? "otro",
      urgencia: urg as 1 | 2 | 3,
      lat,
      lng,
      creado_en: ((b[26] << 24) | (b[27] << 16) | (b[28] << 8) | b[29]) >>> 0,
      titulo,
      descripcion,
      contacto,
      ttl: b[31],
    };
  } catch {
    return null;
  }
}

/** Regla de la malla (gossip): ¿se guarda y se retransmite? Pura, para probar en masa. */
export function decidirRetransmision(yaVisto: boolean, recibido: SOSCompacto): { guardar: boolean; retransmitir: SOSCompacto | null } {
  if (yaVisto) return { guardar: false, retransmitir: null };
  return { guardar: true, retransmitir: recibido.ttl > 0 ? { ...recibido, ttl: recibido.ttl - 1 } : null };
}

/** Sanea para mostrar: rechaza tramas con fecha absurda (reloj roto o spam). */
export function fechaCreible(s: SOSCompacto, ahoraS = Math.floor(Date.now() / 1000)): boolean {
  return s.creado_en <= ahoraS + 3600 && s.creado_en >= ahoraS - 7 * 86400;
}
