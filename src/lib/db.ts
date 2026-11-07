import Dexie, { type EntityTable } from "dexie";
import type { Tipo, Estado } from "./tipos";

/** Fila tal como la devuelve la RPC publicaciones_cercanas (+ flags locales). */
export interface Publicacion {
  id: string;
  client_id: string;
  autor_id: string;
  autor_nombre: string;
  autor_avatar: string | null;
  autor_verificado: boolean;
  tipo: Tipo;
  categoria: string;
  titulo: string;
  descripcion: string | null;
  precio_ref: string | null;
  contacto: string | null;
  lat: number;
  lng: number;
  radio_m: number;
  estado: Estado;
  urgencia: 1 | 2 | 3 | null;
  emergencia_id: string | null;
  imagen_url: string | null;
  creado_en: string;
  distancia_m: number | null;
  avales: number;
  avalado_por_mi: boolean;
  es_mia: boolean;
  /** true si aún no se envió al servidor (cola offline) */
  pendiente?: boolean;
}

/** Parámetros de la RPC publicar(). */
export interface PublicarPayload {
  p_client_id: string;
  p_tipo: Tipo;
  p_titulo: string;
  p_lat: number;
  p_lng: number;
  p_categoria?: string;
  p_descripcion?: string | null;
  p_precio_ref?: string | null;
  p_contacto?: string | null;
  p_radio_m?: number;
  p_urgencia?: 1 | 2 | 3 | null;
  p_emergencia_id?: string | null;
  p_imagen_url?: string | null;
}

export interface OutboxItem {
  seq?: number;
  client_id: string;
  payload: PublicarPayload;
  creado_en: string;
  intentos: number;
  error?: string;
}

/** Aval o respuesta pendiente de enviar. */
export interface AccionPendiente {
  seq?: number;
  tipo: "aval" | "respuesta";
  publicacion_id: string;
  datos: Record<string, unknown>;
  creado_en: string;
  intentos: number;
  error?: string;
}

export interface RecursoEmergencia {
  id: string;
  nombre: string;
  tipo: string;
  telefono: string | null;
  direccion: string | null;
  zona: string | null;
  lat: number | null;
  lng: number | null;
  distancia_m: number | null;
  orden: number;
}

export interface KV {
  key: string;
  value: unknown;
}

class AyniDB extends Dexie {
  publicaciones!: EntityTable<Publicacion, "id">;
  outbox!: EntityTable<OutboxItem, "seq">;
  acciones!: EntityTable<AccionPendiente, "seq">;
  recursos!: EntityTable<RecursoEmergencia, "id">;
  kv!: EntityTable<KV, "key">;

  constructor() {
    super("ayni");
    this.version(1).stores({
      publicaciones: "id, client_id, tipo, estado, creado_en",
      outbox: "++seq, client_id, creado_en",
      acciones: "++seq, publicacion_id, creado_en",
      recursos: "id, tipo, orden",
      kv: "key",
    });
  }
}

export const db = new AyniDB();

export async function kvGet<T>(key: string): Promise<T | undefined> {
  const r = await db.kv.get(key);
  return r?.value as T | undefined;
}

export async function kvSet(key: string, value: unknown): Promise<void> {
  await db.kv.put({ key, value });
}
