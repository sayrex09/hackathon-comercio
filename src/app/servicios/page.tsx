"use client";

import * as React from "react";
import { useApp } from "@/components/app-provider";
import { ListaCercanas, Chip } from "@/components/lista-cercanas";
import { Button } from "@/components/ui/button";
import { CATEGORIAS, TIPOS, TIPOS_SERVICIOS } from "@/lib/tipos";

const OFICIOS = TIPOS.servicio.categorias;

export default function ServiciosPage() {
  const app = useApp();
  const [categoria, setCategoria] = React.useState<string | null>(null);

  return (
    <div className="flex flex-col gap-4">
      <section>
        <h1 className="text-2xl font-bold tracking-tight">Servicios de proximidad</h1>
        <p className="text-sm text-muted-foreground">Oficios del barrio con el Visto Bueno Vecinal: solo avalan vecinos reales de la zona.</p>
      </section>

      <div className="grid grid-cols-5 gap-2">
        {OFICIOS.map((c) => (
          <button
            key={c}
            type="button"
            onClick={() => setCategoria(categoria === c ? null : c)}
            aria-pressed={categoria === c}
            className={`flex flex-col items-center gap-1 rounded-2xl border p-2 text-[11px] font-medium transition ${
              categoria === c ? "border-foreground bg-foreground text-background" : "bg-card"
            }`}
          >
            <span className="text-2xl">{CATEGORIAS[c].emoji}</span>
            {CATEGORIAS[c].label}
          </button>
        ))}
      </div>

      <div className="flex items-center gap-2">
        <Chip activo={!categoria} onClick={() => setCategoria(null)}>
          Todos
        </Chip>
        <Button variant="outline" className="ml-auto h-9 rounded-full" onClick={() => app.abrirPublicar("servicio")}>
          🛠️ Ofrecer mi servicio
        </Button>
      </div>

      <ListaCercanas
        tipos={TIPOS_SERVICIOS}
        filtrosTipo
        categoria={categoria}
        vacio={
          <>
            <p className="text-base">Aún no hay {categoria ? CATEGORIAS[categoria].label.toLowerCase() : "servicios"} cerca.</p>
            <p className="text-sm">Amplía el radio o publica el tuyo.</p>
          </>
        }
      />
    </div>
  );
}
