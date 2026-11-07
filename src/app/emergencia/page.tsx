"use client";

import * as React from "react";
import { useSearchParams } from "next/navigation";
import { useApp } from "@/components/app-provider";
import { ListaCercanas } from "@/components/lista-cercanas";
import { RedCercanaPanel } from "@/components/red-cercana-panel";
import { Button } from "@/components/ui/button";
import type { RecursoEmergencia } from "@/lib/db";
import { recursosEmergencia } from "@/lib/publicaciones";
import { supabase } from "@/lib/supabase";
import { formatoDistancia } from "@/lib/geo";
import { RECURSOS_TIPO } from "@/lib/tipos";
import { cn } from "@/lib/utils";
import { Phone, WifiOff, MapPin } from "lucide-react";

type Pestaña = "ayuda" | "recursos" | "directorio" | "grupos";

export default function EmergenciaPage() {
  return (
    <React.Suspense>
      <Emergencia />
    </React.Suspense>
  );
}

function Emergencia() {
  const app = useApp();
  const params = useSearchParams();
  const [pestañaElegida, setPestaña] = React.useState<Pestaña | null>((params.get("p") as Pestaña | null) ?? null);
  // sin elección explícita: en emergencia abre "Necesitan ayuda"; si no, el directorio
  const pestaña: Pestaña = pestañaElegida ?? (app.modoEmergencia ? "ayuda" : "directorio");
  const [recursos, setRecursos] = React.useState<RecursoEmergencia[]>([]);
  const [desdeCache, setDesdeCache] = React.useState(false);

  React.useEffect(() => {
    if (app.estadoUbicacion === "cargando") return;
    recursosEmergencia(app.ubicacion)
      .then((r) => {
        setRecursos(r.items);
        setDesdeCache(r.desdeCache);
      })
      .catch(() => {});
  }, [app.ubicacion, app.estadoUbicacion]);

  // Realtime: nuevos reportes/recursos aparecen sin refrescar
  React.useEffect(() => {
    if (!app.session || !app.modoEmergencia) return;
    const canal = supabase()
      .channel("tablero-emergencia")
      .on("postgres_changes", { event: "*", schema: "public", table: "publicaciones" }, () => app.bump())
      .on("postgres_changes", { event: "INSERT", schema: "public", table: "respuestas" }, () => app.bump())
      .subscribe();
    return () => {
      supabase().removeChannel(canal);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [app.session, app.modoEmergencia]);

  const directorio = recursos.filter((r) => r.tipo !== "grupo_apoyo");
  const grupos = recursos.filter((r) => r.tipo === "grupo_apoyo");

  return (
    <div className="flex flex-col gap-4">
      {app.modoEmergencia && app.emergencia ? (
        <section className="rounded-2xl border border-red-300 bg-red-600 p-4 text-white shadow">
          <p className="text-xs font-semibold tracking-wide uppercase opacity-90">Emergencia activa</p>
          <h1 className="text-2xl font-bold leading-tight">{app.emergencia.titulo}</h1>
          {app.emergencia.descripcion && <p className="mt-1 text-sm opacity-90">{app.emergencia.descripcion}</p>}
          <div className="mt-3 grid grid-cols-2 gap-2">
            <Button
              className="h-auto min-h-16 flex-col gap-0.5 whitespace-normal rounded-2xl bg-white px-2 py-2 text-base leading-tight font-bold text-red-700 hover:bg-red-50"
              onClick={() => app.abrirPublicar("emergencia_reporte")}
            >
              <span aria-hidden className="text-xl">🆘</span>
              Necesito ayuda
            </Button>
            <Button
              className="h-auto min-h-16 flex-col gap-0.5 whitespace-normal rounded-2xl bg-red-800 px-2 py-2 text-base leading-tight font-bold text-white hover:bg-red-900"
              onClick={() => app.abrirPublicar("emergencia_recurso")}
            >
              <span aria-hidden className="text-xl">📦</span>
              Ofrezco recurso
            </Button>
          </div>
        </section>
      ) : (
        <section>
          <h1 className="text-2xl font-bold tracking-tight">Emergencias</h1>
          <p className="text-sm text-muted-foreground">
            No hay una emergencia declarada en tu zona. Aquí tienes el directorio y los grupos de apoyo, disponibles incluso sin internet.
          </p>
        </section>
      )}

      <div className="flex gap-1 overflow-x-auto rounded-2xl bg-muted p-1">
        {(
          [
            ["ayuda", "🆘 Necesitan ayuda"],
            ["recursos", "📦 Recursos"],
            ["directorio", "📞 Directorio"],
            ["grupos", "🧑‍🤝‍🧑 Grupos"],
          ] as [Pestaña, string][]
        ).map(([k, label]) => (
          <button
            key={k}
            type="button"
            onClick={() => setPestaña(k)}
            aria-pressed={pestaña === k}
            className={cn("h-10 flex-1 rounded-xl px-2 text-xs font-semibold whitespace-nowrap transition", pestaña === k ? "bg-background shadow-xs" : "text-muted-foreground")}
          >
            {label}
          </button>
        ))}
      </div>

      {pestaña === "ayuda" && (
        <ListaCercanas
          orden="recientes"
          tipos={["emergencia_reporte"]}
          vacio={
            <>
              <p className="text-base">Nadie ha pedido ayuda cerca de ti.</p>
              <p className="text-sm">{app.modoEmergencia ? "Si necesitas ayuda, usa el botón rojo." : "Esta sección se activa cuando se declara una emergencia."}</p>
            </>
          }
        />
      )}
      {pestaña === "recursos" && (
        <ListaCercanas
          orden="recientes"
          tipos={["emergencia_recurso"]}
          vacio={
            <>
              <p className="text-base">Aún nadie ofrece recursos.</p>
              <p className="text-sm">Agua, techo, medicinas, movilidad: cualquier cosa ayuda.</p>
            </>
          }
        />
      )}
      {(pestaña === "ayuda" || pestaña === "recursos") && <RedCercanaPanel />}
      {(pestaña === "directorio" || pestaña === "grupos") && (
        <div className="flex flex-col gap-2">
          {desdeCache && (
            <div className="flex items-center gap-2 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900">
              <WifiOff className="size-4" /> Sin conexión: directorio guardado en tu celular.
            </div>
          )}
          {(pestaña === "directorio" ? directorio : grupos).map((r) => (
            <RecursoItem key={r.id} r={r} />
          ))}
          {recursos.length === 0 && <p className="text-sm text-muted-foreground">Cargando directorio…</p>}
        </div>
      )}
    </div>
  );
}

function RecursoItem({ r }: { r: RecursoEmergencia }) {
  const t = RECURSOS_TIPO[r.tipo] ?? { label: r.tipo, emoji: "📍" };
  const tel = r.telefono?.replace(/\D/g, "");
  const esNacional = tel && tel.length <= 3;
  const maps = r.lat != null && r.lng != null ? `https://www.google.com/maps/dir/?api=1&destination=${r.lat},${r.lng}` : null;
  return (
    <div className={cn("flex items-center gap-3 rounded-2xl border bg-card p-3", esNacional && "border-red-200 bg-red-50")}>
      <span className="text-2xl">{t.emoji}</span>
      <div className="min-w-0 flex-1">
        <p className="truncate font-semibold">{r.nombre}</p>
        <p className="truncate text-xs text-muted-foreground">
          {t.label}
          {r.direccion ? ` · ${r.direccion}` : ""}
          {r.distancia_m != null ? ` · ${formatoDistancia(r.distancia_m)}` : ""}
        </p>
      </div>
      {tel && (
        <a href={`tel:${tel}`} className={cn("flex h-11 items-center gap-1 rounded-xl px-3 font-bold", esNacional ? "bg-red-600 text-white" : "bg-emerald-600 text-white")}>
          <Phone className="size-4" /> {esNacional ? r.telefono : "Llamar"}
        </a>
      )}
      {!tel && maps && (
        <a href={maps} target="_blank" rel="noopener noreferrer" className="flex h-11 items-center gap-1 rounded-xl bg-muted px-3 text-sm font-medium">
          <MapPin className="size-4" /> Ir
        </a>
      )}
    </div>
  );
}
