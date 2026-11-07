"use client";

import * as React from "react";
import Link from "next/link";
import { useRouter, useSearchParams } from "next/navigation";
import { useApp } from "@/components/app-provider";
import { ListaCercanas } from "@/components/lista-cercanas";
import { kvGet } from "@/lib/db";
import { TIPOS_NORMALES } from "@/lib/tipos";
import { MapPin, LocateFixed } from "lucide-react";

export default function InicioPage() {
  return (
    <React.Suspense>
      <Inicio />
    </React.Suspense>
  );
}

function Inicio() {
  const app = useApp();
  const router = useRouter();
  const params = useSearchParams();

  // primera vez → tutorial
  React.useEffect(() => {
    kvGet<boolean>("tutorial_visto").then((v) => {
      if (!v) router.replace("/bienvenida");
    });
  }, [router]);

  // atajo del manifest: /?publicar=1
  React.useEffect(() => {
    if (params.get("publicar") === "1") app.abrirPublicar();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [params]);

  return (
    <div className="flex flex-col gap-4">
      <section>
        <h1 className="text-2xl font-bold tracking-tight">Cerca de ti</h1>
        <p className="flex items-center gap-1 text-sm text-muted-foreground">
          <MapPin className="size-3.5" />
          {app.estadoUbicacion === "gps" && "Usando tu ubicación actual"}
          {app.estadoUbicacion === "guardada" && "Última ubicación conocida"}
          {app.estadoUbicacion === "cargando" && "Buscando tu ubicación…"}
          {(app.estadoUbicacion === "demo" || app.estadoUbicacion === "denegada") && (
            <>
              Ubicación de referencia (Miraflores)
              <button type="button" onClick={() => app.actualizarUbicacion()} className="ml-1 inline-flex items-center gap-1 underline">
                <LocateFixed className="size-3.5" /> usar mi GPS
              </button>
            </>
          )}
        </p>
      </section>

      <div className="grid grid-cols-3 gap-2">
        <Atajo href="/servicios" emoji="🛠️" label="Servicios" sub="avalados por vecinos" />
        <Atajo href="/muro" emoji="🤝" label="Favores" sub="sin dinero" />
        <Atajo href="/emergencia" emoji="🆘" label="Emergencia" sub="directorio y ayuda" rojo={app.modoEmergencia} />
      </div>

      <ListaCercanas tipos={TIPOS_NORMALES} filtrosTipo />
    </div>
  );
}

function Atajo({ href, emoji, label, sub, rojo }: { href: string; emoji: string; label: string; sub: string; rojo?: boolean }) {
  return (
    <Link href={href} className={`rounded-2xl border p-3 text-center shadow-xs active:scale-[0.98] ${rojo ? "border-red-300 bg-red-50" : "bg-card"}`}>
      <div className="text-2xl">{emoji}</div>
      <div className="text-sm font-semibold">{label}</div>
      <div className="text-[11px] text-muted-foreground">{sub}</div>
    </Link>
  );
}
