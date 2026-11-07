"use client";

/**
 * Carga familiar: personas a mi cargo (hijos, adultos mayores…).
 * - Datos, foto y vectores faciales viven SOLO en IndexedDB de este celular (nunca se suben).
 * - Si alguien se pierde, se publica un SOS "Persona desaparecida" (sin foto ni vector) que aparece en
 *   Emergencias → "Necesitan ayuda". Funciona sin red: queda en la cola y se envía solo al volver la señal.
 */
import { db, kvGet, type Familiar } from "./db";
import { publicar } from "./publicaciones";
import { esErrorDeRed } from "./supabase";
import type { Ubicacion } from "./geo";

export const PARENTESCOS = ["Hijo/a", "Pareja", "Madre/Padre", "Abuelo/a", "Hermano/a", "Otro familiar"];

export const listarFamilia = () => db.familia.orderBy("creado_en").toArray();

export async function agregarFamiliar(d: Pick<Familiar, "nombre" | "parentesco" | "edad" | "senas" | "foto" | "vectores">): Promise<Familiar> {
  const f: Familiar = {
    id: crypto.randomUUID(),
    ...d,
    nombre: d.nombre.trim(),
    senas: d.senas.trim(),
    reporte_client_id: null,
    desaparecido_desde: null,
    creado_en: new Date().toISOString(),
  };
  await db.familia.add(f);
  return f;
}

export const quitarFamiliar = (id: string) => db.familia.delete(id);

/** Miniatura cuadrada (JPEG ~160 px) del frame actual de un <video>. */
export function miniaturaDe(video: HTMLVideoElement, lado = 160): string | null {
  const w = video.videoWidth, h = video.videoHeight;
  if (!w || !h) return null;
  const c = document.createElement("canvas");
  c.width = c.height = lado;
  const m = Math.min(w, h);
  c.getContext("2d")!.drawImage(video, (w - m) / 2, (h - m) / 2, m, m, 0, 0, lado, lado);
  return c.toDataURL("image/jpeg", 0.7);
}

export { mejorCoincidencia } from "./vectores";

export function tituloDesaparecido(f: Pick<Familiar, "nombre" | "edad">): string {
  const base = `Desaparecido/a: ${f.nombre}${f.edad != null ? ` (${f.edad} años)` : ""}`;
  return base.slice(0, 80);
}

/** Publica el SOS de persona desaparecida (offline-first) y marca al familiar. */
export async function reportarDesaparecido(
  f: Familiar,
  ctx: { ubicacion: Ubicacion; radio_m: number; emergencia_id: string | null; autor: { id: string; nombre: string; verificado: boolean }; telefono: string | null },
): Promise<{ pendiente: boolean }> {
  const pub = await publicar(
    {
      tipo: "emergencia_reporte",
      categoria: "desaparecido",
      urgencia: 3,
      titulo: tituloDesaparecido(f),
      descripcion: [f.parentesco, f.senas && `Señas: ${f.senas}`, "Último lugar conocido: la ubicación de este reporte."].filter(Boolean).join(". "),
      contacto: ctx.telefono,
      emergencia_id: ctx.emergencia_id,
      ubicacion: ctx.ubicacion,
      radio_m: Math.max(ctx.radio_m, 3000),
    },
    ctx.autor,
  );
  await db.familia.update(f.id, { reporte_client_id: pub.client_id, desaparecido_desde: new Date().toISOString() });
  return { pendiente: !!pub.pendiente };
}

/** Marca "ya apareció": si el SOS aún no salió, lo retira de la cola; si ya salió, cierra el reporte (o lo encola). */
export async function marcarEncontrado(f: Familiar): Promise<{ encolado: boolean }> {
  const cid = f.reporte_client_id;
  let encolado = false;
  if (cid) {
    const enCola = await db.outbox.where("client_id").equals(cid).first();
    if (enCola) {
      await db.transaction("rw", db.outbox, db.publicaciones, async () => {
        await db.outbox.delete(enCola.seq!);
        await db.publicaciones.delete(cid);
      });
    } else {
      const local = await db.publicaciones.where("client_id").equals(cid).first();
      if (local) await db.publicaciones.put({ ...local, estado: "resuelta" });
      if (typeof navigator !== "undefined" && navigator.onLine) {
        try {
          const { supabase } = await import("./supabase");
          const { error } = await supabase().from("publicaciones").update({ estado: "resuelta" }).eq("client_id", cid);
          if (error) throw error;
        } catch (e) {
          if (!esErrorDeRed(e)) throw e;
          encolado = true;
        }
      } else encolado = true;
      if (encolado) await db.acciones.add({ tipo: "estado", publicacion_id: cid, datos: { client_id: cid, estado: "resuelta" }, creado_en: new Date().toISOString(), intentos: 0 });
    }
  }
  if (cid) await db.sos_red.delete(cid); // deja de mostrarse/retransmitirse como activo
  await db.familia.update(f.id, { reporte_client_id: null, desaparecido_desde: null });
  return { encolado };
}

export async function telefonoGuardado(): Promise<string | null> {
  const p = await kvGet<{ telefono: string | null }>("perfil");
  return p?.telefono ?? null;
}
