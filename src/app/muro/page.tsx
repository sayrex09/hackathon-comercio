"use client";

import * as React from "react";
import { useApp } from "@/components/app-provider";
import { ListaCercanas, Chip } from "@/components/lista-cercanas";
import { Button } from "@/components/ui/button";
import { CATEGORIAS, TIPOS, type Tipo } from "@/lib/tipos";

export default function MuroPage() {
  const app = useApp();
  const [pestaña, setPestaña] = React.useState<Tipo>("favor_pide");
  const [categoria, setCategoria] = React.useState<string | null>(null);
  const cats = TIPOS.favor_pide.categorias;

  return (
    <div className="flex flex-col gap-4">
      <section>
        <h1 className="text-2xl font-bold tracking-tight">Cadena de favores</h1>
        <p className="text-sm text-muted-foreground">Sin dinero: préstamos, donaciones, habilidades, movilidad y ayuda entre vecinos.</p>
      </section>

      <div className="grid grid-cols-2 gap-2 rounded-2xl bg-muted p-1">
        {(["favor_pide", "favor_ofrece"] as Tipo[]).map((t) => (
          <button
            key={t}
            type="button"
            onClick={() => setPestaña(t)}
            aria-pressed={pestaña === t}
            className={`h-11 rounded-xl text-sm font-semibold transition ${pestaña === t ? "bg-background shadow-xs" : "text-muted-foreground"}`}
          >
            {TIPOS[t].emoji} {t === "favor_pide" ? "Piden" : "Ofrecen"}
          </button>
        ))}
      </div>

      <div className="flex gap-2 overflow-x-auto pb-1">
        <Chip activo={!categoria} onClick={() => setCategoria(null)}>
          Todo
        </Chip>
        {cats.map((c) => (
          <Chip key={c} activo={categoria === c} onClick={() => setCategoria(categoria === c ? null : c)}>
            {CATEGORIAS[c].emoji} {CATEGORIAS[c].label}
          </Chip>
        ))}
      </div>

      <Button className="h-12 rounded-2xl text-base" onClick={() => app.abrirPublicar(pestaña)}>
        {pestaña === "favor_pide" ? "🙏 Pedir un favor" : "🤝 Ofrecer un favor"}
      </Button>

      <ListaCercanas
        tipos={[pestaña]}
        categoria={categoria}
        vacio={
          <>
            <p className="text-base">{pestaña === "favor_pide" ? "Nadie pide nada por ahora." : "Nadie ofrece nada por ahora."}</p>
            <p className="text-sm">Sé el primero: toma menos de 10 segundos.</p>
          </>
        }
      />
    </div>
  );
}
