"use client";

import * as React from "react";
import dynamic from "next/dynamic";
import { useApp } from "@/components/app-provider";
import { Chip } from "@/components/lista-cercanas";
import { Skeleton } from "@/components/ui/skeleton";
import type { Publicacion } from "@/lib/db";
import { listarCercanas } from "@/lib/publicaciones";
import { RADIOS, TIPOS, TIPOS_EMERGENCIA, TIPOS_NORMALES, type Tipo } from "@/lib/tipos";
import { WifiOff } from "lucide-react";

const MapaLeaflet = dynamic(() => import("@/components/mapa-leaflet"), { ssr: false, loading: () => <Skeleton className="h-full w-full" /> });

export default function MapaPage() {
  const app = useApp();
  const [filtro, setFiltro] = React.useState<Tipo | null>(null);
  const [items, setItems] = React.useState<Publicacion[]>([]);
  const [desdeCache, setDesdeCache] = React.useState(false);

  const tipos = React.useMemo(() => (filtro ? [filtro] : app.modoEmergencia ? [...TIPOS_EMERGENCIA, ...TIPOS_NORMALES] : TIPOS_NORMALES), [filtro, app.modoEmergencia]);

  React.useEffect(() => {
    if (app.estadoUbicacion === "cargando") return;
    listarCercanas({ ubicacion: app.ubicacion, radio_m: app.radio_m, tipos })
      .then((r) => {
        setItems(r.items);
        setDesdeCache(r.desdeCache);
      })
      .catch(() => {});
  }, [app.ubicacion, app.radio_m, app.estadoUbicacion, app.version, tipos]);

  return (
    <div className="-mx-4 -mt-4 flex flex-col" style={{ height: "calc(100dvh - 3.5rem - 4rem)" }}>
      <div className="flex gap-2 overflow-x-auto px-4 py-2">
        <Chip activo={filtro === null} onClick={() => setFiltro(null)}>
          Todo
        </Chip>
        {(app.modoEmergencia ? [...TIPOS_EMERGENCIA, ...TIPOS_NORMALES] : TIPOS_NORMALES).map((t) => (
          <Chip key={t} activo={filtro === t} onClick={() => setFiltro(filtro === t ? null : t)}>
            {TIPOS[t].emoji} {TIPOS[t].corto}
          </Chip>
        ))}
        <select aria-label="Radio" value={app.radio_m} onChange={(e) => app.setRadio(Number(e.target.value))} className="ml-auto h-9 shrink-0 rounded-full border bg-background px-3 text-sm">
          {RADIOS.map((r) => (
            <option key={r.m} value={r.m}>
              📍 {r.label}
            </option>
          ))}
        </select>
      </div>
      {desdeCache && (
        <div className="mx-4 mb-2 flex items-center gap-2 rounded-xl bg-amber-50 px-3 py-1.5 text-xs text-amber-900">
          <WifiOff className="size-3.5" /> Sin conexión: pines guardados; el mapa de fondo puede no cargar.
        </div>
      )}
      <div className="relative flex-1">
        <MapaLeaflet centro={app.ubicacion} radio_m={app.radio_m} items={items} />
        <div className="pointer-events-none absolute right-3 bottom-3 z-[400] rounded-full bg-background/90 px-3 py-1 text-xs shadow">{items.length} cerca de ti</div>
      </div>
    </div>
  );
}
