"use client";

import * as React from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { toast } from "sonner";
import { useApp } from "@/components/app-provider";
import { VerificarCuenta } from "@/components/verificar-cuenta";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import { Textarea } from "@/components/ui/textarea";
import type { Publicacion } from "@/lib/db";
import { avalar, cambiarEstado, detalleExtra, obtenerPublicacion, responder, type AvalDetalle, type RespuestaDetalle } from "@/lib/publicaciones";
import { mensajeError } from "@/lib/supabase";
import { enlaceWhatsApp, formatoDistancia, haceCuanto } from "@/lib/geo";
import { CATEGORIAS, ESTADOS, TIPOS, URGENCIAS } from "@/lib/tipos";
import { cn } from "@/lib/utils";
import { ArrowLeft, BadgeCheck, Check, Clock, Loader2, MapPin, MessageCircle, Navigation, ThumbsUp, WifiOff } from "lucide-react";

// Ruta /p?id=<uuid> (en vez de /p/[id]) para poder exportarse como sitio estático dentro de la app Android (Capacitor).
export default function DetallePage() {
  return (
    <React.Suspense>
      <Detalle />
    </React.Suspense>
  );
}

function Detalle() {
  const id = useSearchParams().get("id") ?? "";
  const app = useApp();
  const router = useRouter();
  const [p, setP] = React.useState<Publicacion | null | undefined>(undefined);
  const [desdeCache, setDesdeCache] = React.useState(false);
  const [extra, setExtra] = React.useState<{ avales: AvalDetalle[]; respuestas: RespuestaDetalle[] }>({ avales: [], respuestas: [] });
  const [verificar, setVerificar] = React.useState(false);
  const [comentario, setComentario] = React.useState("");
  const [ocupado, setOcupado] = React.useState<string | null>(null);

  const cargar = React.useCallback(async () => {
    try {
      const r = await obtenerPublicacion(id, app.ubicacion);
      setP(r.item);
      setDesdeCache(r.desdeCache);
      if (!r.desdeCache && r.item) setExtra(await detalleExtra(id));
    } catch (e) {
      toast.error(mensajeError(e));
      setP(null);
    }
  }, [id, app.ubicacion]);

  React.useEffect(() => {
    if (app.estadoUbicacion !== "cargando") cargar();
  }, [cargar, app.estadoUbicacion, app.version]);

  if (p === undefined) {
    return (
      <div className="flex flex-col gap-3">
        <Skeleton className="h-8 w-40" />
        <Skeleton className="h-40 rounded-2xl" />
        <Skeleton className="h-14 rounded-2xl" />
      </div>
    );
  }
  if (p === null) {
    return (
      <div className="py-10 text-center text-muted-foreground">
        <p>No encontramos esta publicación.</p>
        <Button variant="outline" className="mt-4" onClick={() => router.back()}>
          Volver
        </Button>
      </div>
    );
  }

  const t = TIPOS[p.tipo];
  const cat = CATEGORIAS[p.categoria];
  const urg = p.urgencia ? URGENCIAS.find((u) => u.n === p.urgencia) : null;
  const wa = enlaceWhatsApp(p.contacto, `Hola ${p.autor_nombre}, te escribo por Ayni sobre "${p.titulo}"`);
  const yaRespondi = extra.respuestas.some((r) => r.usuario_id === app.session?.user.id && r.tipo !== "comentario");
  const esPedido = p.tipo === "favor_pide" || p.tipo === "emergencia_reporte";

  async function onAvalar() {
    if (!app.perfil?.verificado) {
      setVerificar(true);
      return;
    }
    setOcupado("aval");
    try {
      const r = await avalar(p!.id, app.ubicacion, comentario);
      if (r.encolado) toast.info("Sin conexión: tu aval se enviará al reconectar.", { icon: <WifiOff className="size-4" /> });
      else toast.success(`¡Avalado! Ahora ${r.avales} ${r.avales === 1 ? "vecino lo avala" : "vecinos lo avalan"}.`);
      setComentario("");
      app.bump();
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  async function onResponder(tipo: "ofrezco_ayuda" | "voy_en_camino", texto?: string) {
    if (!app.session) return;
    setOcupado(tipo);
    try {
      const r = await responder(p!.id, app.session.user.id, tipo, texto);
      if (r.encolado) toast.info("Sin conexión: se enviará al reconectar.", { icon: <WifiOff className="size-4" /> });
      else toast.success(tipo === "voy_en_camino" ? "Avisamos que vas en camino. ¡Gracias, vecino!" : "Le avisamos que puedes ayudar.");
      app.bump();
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  async function onResolver() {
    setOcupado("resolver");
    try {
      await cambiarEstado(p!.id, "resuelta");
      toast.success("Marcada como resuelta.");
      app.bump();
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  return (
    <div className="flex flex-col gap-4">
      <button type="button" onClick={() => router.back()} className="inline-flex items-center gap-1 text-sm text-muted-foreground">
        <ArrowLeft className="size-4" /> Volver
      </button>

      {desdeCache && (
        <div className="flex items-center gap-2 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900">
          <WifiOff className="size-4" /> Sin conexión: datos guardados en tu celular.
        </div>
      )}

      <article className={cn("rounded-2xl border bg-card p-4 shadow-xs", t.emergencia && p.urgencia === 3 && "border-red-300 bg-red-50")}>
        <div className="mb-2 flex flex-wrap items-center gap-1.5 text-xs">
          <span className={cn("rounded-full border px-2 py-0.5 font-medium", t.color)}>
            {t.emoji} {t.corto}
          </span>
          {cat && p.categoria !== "otro" && (
            <span className="rounded-full bg-muted px-2 py-0.5">
              {cat.emoji} {cat.label}
            </span>
          )}
          {urg && <span className={cn("rounded-full px-2 py-0.5 font-semibold", urg.color)}>{urg.label}</span>}
          <span className={cn("rounded-full px-2 py-0.5", ESTADOS[p.estado].color)}>{ESTADOS[p.estado].label}</span>
          {p.pendiente && (
            <span className="inline-flex items-center gap-1 rounded-full bg-amber-100 px-2 py-0.5 text-amber-900">
              <Clock className="size-3" /> Pendiente de enviar
            </span>
          )}
        </div>
        <h1 className="text-xl font-bold leading-tight">{p.titulo}</h1>
        {p.descripcion && <p className="mt-2 whitespace-pre-line text-base">{p.descripcion}</p>}
        {p.precio_ref && <p className="mt-2 text-base font-medium">💰 {p.precio_ref}</p>}
        <div className="mt-3 flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-muted-foreground">
          <span className="inline-flex items-center gap-1">
            <MapPin className="size-3.5" /> {formatoDistancia(p.distancia_m)}
            {esPedido && !p.es_mia && <span className="text-xs">(ubicación aproximada)</span>}
          </span>
          <span className="inline-flex items-center gap-1">
            {p.autor_nombre}
            {p.autor_verificado && <BadgeCheck className="size-3.5 text-sky-600" />}· {haceCuanto(p.creado_en)}
          </span>
        </div>
      </article>

      {/* Acciones */}
      <div className="grid grid-cols-2 gap-2">
        {wa && !p.es_mia && (
          <Button
            nativeButton={false}
            render={<a href={wa} target="_blank" rel="noopener noreferrer" />}
            className="col-span-2 h-14 rounded-2xl bg-[#25D366] text-base text-white hover:bg-[#1fb95a]"
          >
            <MessageCircle className="size-5" /> Contactar por WhatsApp
          </Button>
        )}
        {!p.es_mia && !p.pendiente && (p.tipo === "servicio" || p.tipo === "recomendacion" || p.tipo === "favor_ofrece") && (
          <Button
            variant={p.avalado_por_mi ? "secondary" : "default"}
            className="col-span-2 h-14 rounded-2xl text-base"
            onClick={onAvalar}
            disabled={ocupado === "aval" || p.avalado_por_mi}
          >
            {ocupado === "aval" ? <Loader2 className="animate-spin" /> : <ThumbsUp className="size-5" />}
            {p.avalado_por_mi ? "Ya lo avalaste" : "Avalar (Visto Bueno Vecinal)"}
          </Button>
        )}
        {!p.es_mia && !p.pendiente && esPedido && p.estado !== "resuelta" && p.estado !== "cerrada" && (
          <>
            <Button
              className={cn("h-14 rounded-2xl text-base", p.tipo === "emergencia_reporte" && "bg-red-600 text-white hover:bg-red-700")}
              onClick={() => onResponder("voy_en_camino")}
              disabled={!!ocupado || yaRespondi}
            >
              {ocupado === "voy_en_camino" ? <Loader2 className="animate-spin" /> : <Navigation className="size-5" />}
              {yaRespondi ? "Ya respondiste" : "Voy en camino"}
            </Button>
            <Button variant="outline" className="h-14 rounded-2xl text-base" onClick={() => onResponder("ofrezco_ayuda")} disabled={!!ocupado || yaRespondi}>
              {ocupado === "ofrezco_ayuda" ? <Loader2 className="animate-spin" /> : "🤝"} Puedo ayudar
            </Button>
          </>
        )}
        {p.es_mia && !p.pendiente && p.estado !== "resuelta" && p.estado !== "cerrada" && (
          <Button variant="outline" className="col-span-2 h-12 rounded-2xl" onClick={onResolver} disabled={!!ocupado}>
            <Check className="size-5" /> Marcar como resuelta
          </Button>
        )}
      </div>

      {!p.es_mia && !p.avalado_por_mi && (p.tipo === "servicio" || p.tipo === "recomendacion") && (
        <Textarea value={comentario} onChange={(e) => setComentario(e.target.value)} placeholder="Cuéntales a tus vecinos por qué lo recomiendas (opcional)" rows={2} maxLength={280} />
      )}

      {/* Avales */}
      {(p.avales > 0 || extra.avales.length > 0) && (
        <section>
          <h2 className="mb-2 text-base font-semibold">
            <ThumbsUp className="mr-1 inline size-4 text-emerald-700" /> {p.avales} {p.avales === 1 ? "vecino lo avala" : "vecinos lo avalan"}
          </h2>
          <ul className="flex flex-col gap-2">
            {extra.avales.map((a) => (
              <li key={a.id} className="rounded-xl bg-muted/60 px-3 py-2 text-sm">
                <span className="font-medium">{a.perfiles?.nombre ?? "Vecino"}</span>
                {a.comentario && <span className="text-muted-foreground"> — {a.comentario}</span>}
              </li>
            ))}
          </ul>
        </section>
      )}

      {/* Respuestas */}
      {extra.respuestas.length > 0 && (
        <section>
          <h2 className="mb-2 text-base font-semibold">Respuestas</h2>
          <ul className="flex flex-col gap-2">
            {extra.respuestas.map((r) => (
              <li key={r.id} className="rounded-xl bg-muted/60 px-3 py-2 text-sm">
                <span className="font-medium">{r.perfiles?.nombre ?? "Vecino"}</span>{" "}
                <span className="text-muted-foreground">
                  {r.tipo === "voy_en_camino" ? "🚶 va en camino" : r.tipo === "ofrezco_ayuda" ? "🤝 puede ayudar" : ""}
                  {r.texto ? ` — ${r.texto}` : ""} · {haceCuanto(r.creado_en)}
                </span>
              </li>
            ))}
          </ul>
        </section>
      )}

      <VerificarCuenta open={verificar} onOpenChange={setVerificar} />
    </div>
  );
}
