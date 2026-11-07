"use client";

import Link from "next/link";
import { Badge } from "@/components/ui/badge";
import { formatoDistancia, haceCuanto } from "@/lib/geo";
import type { Publicacion } from "@/lib/db";
import { CATEGORIAS, ESTADOS, TIPOS, URGENCIAS } from "@/lib/tipos";
import { cn } from "@/lib/utils";
import { BadgeCheck, Clock, MapPin, ThumbsUp } from "lucide-react";

export function PublicacionCard({ p, compacta = false }: { p: Publicacion; compacta?: boolean }) {
  const t = TIPOS[p.tipo];
  const cat = CATEGORIAS[p.categoria];
  const urg = p.urgencia ? URGENCIAS.find((u) => u.n === p.urgencia) : null;
  const esEmergencia = t.emergencia;

  const clases = cn(
        "block rounded-2xl border bg-card p-4 shadow-xs transition active:scale-[0.99]",
        esEmergencia && p.urgencia === 3 && "border-red-300 bg-red-50",
        p.pendiente && "border-dashed border-amber-300 bg-amber-50/60",
      );
  const contenido = (
    <>
      <div className="mb-1 flex flex-wrap items-center gap-1.5 text-xs">
        <span className={cn("rounded-full border px-2 py-0.5 font-medium", t.color)}>
          {t.emoji} {t.corto}
        </span>
        {cat && p.categoria !== "otro" && (
          <span className="rounded-full bg-muted px-2 py-0.5 text-muted-foreground">
            {cat.emoji} {cat.label}
          </span>
        )}
        {urg && <span className={cn("rounded-full px-2 py-0.5 font-semibold", urg.color)}>{urg.label}</span>}
        {p.estado !== "activa" && <span className={cn("rounded-full px-2 py-0.5", ESTADOS[p.estado].color)}>{ESTADOS[p.estado].label}</span>}
        {p.via_red && (
          <span className="ml-auto inline-flex items-center gap-1 rounded-full bg-indigo-100 px-2 py-0.5 font-medium text-indigo-900">
            📡 Red cercana · sin verificar
          </span>
        )}
        {p.pendiente && (
          <span className="ml-auto inline-flex items-center gap-1 rounded-full bg-amber-100 px-2 py-0.5 font-medium text-amber-900">
            <Clock className="size-3" /> Pendiente de enviar
          </span>
        )}
      </div>

      <h3 className="text-base font-semibold leading-snug">{p.titulo}</h3>
      {!compacta && p.descripcion && <p className="mt-0.5 line-clamp-2 text-sm text-muted-foreground">{p.descripcion}</p>}

      <div className="mt-2 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
        <span className="inline-flex items-center gap-1">
          <MapPin className="size-3.5" /> {formatoDistancia(p.distancia_m)}
        </span>
        {p.avales > 0 && (
          <span className="inline-flex items-center gap-1 font-medium text-emerald-700">
            <ThumbsUp className="size-3.5" /> {p.avales} {p.avales === 1 ? "vecino lo avala" : "vecinos lo avalan"}
          </span>
        )}
        {p.precio_ref && <Badge variant="secondary">{p.precio_ref}</Badge>}
        <span className="ml-auto inline-flex items-center gap-1">
          {p.autor_nombre}
          {p.autor_verificado && <BadgeCheck className="size-3.5 text-sky-600" aria-label="Vecino verificado" />}
          · {haceCuanto(p.creado_en)}
        </span>
      </div>
    </>
  );
  return p.via_red ? <div className={clases}>{contenido}</div> : <Link href={`/p?id=${p.id}`} className={clases}>{contenido}</Link>;
}
