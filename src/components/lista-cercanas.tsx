"use client";

import * as React from "react";
import { useApp } from "@/components/app-provider";
import { PublicacionCard } from "@/components/publicacion-card";
import { Skeleton } from "@/components/ui/skeleton";
import { Button } from "@/components/ui/button";
import { listarCercanas } from "@/lib/publicaciones";
import { mensajeError } from "@/lib/supabase";
import { RADIOS, TIPOS, type Tipo } from "@/lib/tipos";
import type { Publicacion } from "@/lib/db";
import { cn } from "@/lib/utils";
import { WifiOff, RefreshCw } from "lucide-react";

interface Props {
  /** tipos que se muestran (null = todos los normales) */
  tipos: Tipo[];
  /** chips de filtro por tipo dentro de la lista */
  filtrosTipo?: boolean;
  /** filtro por categoría (p. ej. directorio de oficios) */
  categoria?: string | null;
  soloActivas?: boolean;
  orden?: "relevancia" | "recientes";
  vacio?: React.ReactNode;
  compacta?: boolean;
  /** se llama cuando cambian los datos (para el mapa) */
  onItems?: (items: Publicacion[]) => void;
}

export function ListaCercanas({ tipos, filtrosTipo = false, categoria = null, soloActivas = true, orden, vacio, compacta, onItems }: Props) {
  const app = useApp();
  const [filtro, setFiltro] = React.useState<Tipo | null>(null);
  const [items, setItems] = React.useState<Publicacion[] | null>(null);
  const [desdeCache, setDesdeCache] = React.useState(false);
  const [error, setError] = React.useState<string | null>(null);
  const [cargando, setCargando] = React.useState(false);

  const tiposActivos = React.useMemo(() => (filtro ? [filtro] : tipos), [filtro, tipos]);

  const cargar = React.useCallback(async () => {
    setCargando(true);
    setError(null);
    try {
      const r = await listarCercanas({ ubicacion: app.ubicacion, radio_m: app.radio_m, tipos: tiposActivos, soloActivas, orden });
      const lista = categoria ? r.items.filter((p) => p.categoria === categoria) : r.items;
      setItems(lista);
      setDesdeCache(r.desdeCache);
      onItems?.(lista);
    } catch (e) {
      setError(mensajeError(e));
    } finally {
      setCargando(false);
    }
  }, [app.ubicacion, app.radio_m, tiposActivos, soloActivas, orden, categoria, onItems]);

  React.useEffect(() => {
    if (app.estadoUbicacion === "cargando") return;
    cargar();
  }, [cargar, app.estadoUbicacion, app.version]);

  return (
    <div className="flex flex-col gap-3">
      <div className="flex flex-wrap items-center gap-2">
        {filtrosTipo && (
          <>
            <Chip activo={filtro === null} onClick={() => setFiltro(null)}>
              Todo
            </Chip>
            {tipos.map((t) => (
              <Chip key={t} activo={filtro === t} onClick={() => setFiltro(filtro === t ? null : t)}>
                {TIPOS[t].emoji} {TIPOS[t].corto}
              </Chip>
            ))}
          </>
        )}
        <select
          aria-label="Radio de búsqueda"
          value={app.radio_m}
          onChange={(e) => app.setRadio(Number(e.target.value))}
          className="ml-auto h-9 rounded-full border bg-background px-3 text-sm"
        >
          {RADIOS.map((r) => (
            <option key={r.m} value={r.m}>
              📍 {r.label}
            </option>
          ))}
        </select>
      </div>

      {desdeCache && (
        <div className="flex items-center gap-2 rounded-xl bg-amber-50 px-3 py-2 text-sm text-amber-900">
          <WifiOff className="size-4 shrink-0" />
          Sin conexión: mostrando lo último que vimos de tu zona.
          <Button variant="ghost" size="sm" className="ml-auto" onClick={cargar}>
            <RefreshCw className={cn("size-4", cargando && "animate-spin")} />
          </Button>
        </div>
      )}

      {error && (
        <div className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-900">
          {error}{" "}
          <button className="underline" onClick={cargar}>
            Reintentar
          </button>
        </div>
      )}

      {items === null ? (
        <div className="flex flex-col gap-3">
          <Skeleton className="h-28 rounded-2xl" />
          <Skeleton className="h-28 rounded-2xl" />
          <Skeleton className="h-28 rounded-2xl" />
        </div>
      ) : items.length === 0 ? (
        <div className="rounded-2xl border border-dashed p-6 text-center text-muted-foreground">
          {vacio ?? (
            <>
              <p className="text-base">Nada por aquí todavía.</p>
              <p className="text-sm">Amplía el radio o sé el primero en publicar.</p>
            </>
          )}
        </div>
      ) : (
        <ul className="flex flex-col gap-3">
          {items.map((p) => (
            <li key={p.id}>
              <PublicacionCard p={p} compacta={compacta} />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

export function Chip({ activo, onClick, children, className }: { activo?: boolean; onClick?: () => void; children: React.ReactNode; className?: string }) {
  return (
    <button
      type="button"
      onClick={onClick}
      aria-pressed={activo}
      className={cn(
        "h-9 rounded-full border px-3 text-sm whitespace-nowrap transition",
        activo ? "border-foreground bg-foreground text-background" : "border-border bg-background text-foreground",
        className,
      )}
    >
      {children}
    </button>
  );
}
