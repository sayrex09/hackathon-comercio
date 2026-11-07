"use client";

import * as React from "react";
import { toast } from "sonner";
import { useApp } from "@/components/app-provider";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { supabase, mensajeError } from "@/lib/supabase";
import { EMERGENCIA_TIPOS } from "@/lib/tipos";
import { cn } from "@/lib/utils";
import { Loader2, ShieldAlert } from "lucide-react";

interface EmergenciaFila {
  id: string;
  titulo: string;
  tipo: string;
  radio_m: number;
  activa: boolean;
  creado_en: string;
}

/** Panel oculto de moderación: declarar / cerrar emergencias. Solo rol "moderador". */
export default function AdminPage() {
  const app = useApp();
  const [titulo, setTitulo] = React.useState("Sismo 7.0 – Lima");
  const [tipo, setTipo] = React.useState("sismo");
  const [descripcion, setDescripcion] = React.useState("Sismo de magnitud 7.0 con epicentro frente a Lima. Reporta tu situación y ofrece recursos.");
  const [radio, setRadio] = React.useState(5000);
  const [lista, setLista] = React.useState<EmergenciaFila[]>([]);
  const [ocupado, setOcupado] = React.useState<string | null>(null);

  const cargar = React.useCallback(async () => {
    const { data } = await supabase().from("emergencias").select("id, titulo, tipo, radio_m, activa, creado_en").order("creado_en", { ascending: false }).limit(10);
    setLista((data ?? []) as EmergenciaFila[]);
  }, []);

  React.useEffect(() => {
    cargar();
  }, [cargar, app.version]);

  async function declarar() {
    setOcupado("declarar");
    try {
      const { error } = await supabase().rpc("declarar_emergencia", {
        p_titulo: titulo.trim(),
        p_tipo: tipo,
        p_lat: app.ubicacion.lat,
        p_lng: app.ubicacion.lng,
        p_radio_m: radio,
        p_descripcion: descripcion.trim() || null,
      });
      if (error) throw error;
      toast.success("Emergencia declarada. Todos los vecinos de la zona pasan a Modo Emergencia.");
      await app.revisarEmergencia();
      cargar();
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  async function cerrar(id: string) {
    setOcupado(id);
    try {
      const { error } = await supabase().rpc("cerrar_emergencia", { p_id: id });
      if (error) throw error;
      toast.success("Emergencia cerrada.");
      await app.revisarEmergencia();
      cargar();
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  if (app.perfil && app.perfil.rol !== "moderador") {
    return (
      <div className="py-10 text-center text-muted-foreground">
        <ShieldAlert className="mx-auto mb-2 size-8" />
        <p>Solo los moderadores pueden entrar aquí.</p>
        <p className="text-sm">Demo local: inicia sesión como moderador@ayni.pe desde tu perfil (verificar con correo).</p>
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-4">
      <section>
        <h1 className="text-2xl font-bold tracking-tight">Moderación</h1>
        <p className="text-sm text-muted-foreground">Declara una emergencia centrada en tu ubicación actual. Los vecinos dentro del radio verán la app en Modo Emergencia.</p>
      </section>

      <section className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
        <Input value={titulo} onChange={(e) => setTitulo(e.target.value)} placeholder="Título" className="h-12 text-base" />
        <div className="flex flex-wrap gap-2">
          {EMERGENCIA_TIPOS.map((t) => (
            <button
              key={t.v}
              type="button"
              onClick={() => setTipo(t.v)}
              className={cn("rounded-full border px-3 py-2 text-sm", tipo === t.v ? "border-foreground bg-foreground text-background" : "bg-background")}
            >
              {t.emoji} {t.label}
            </button>
          ))}
        </div>
        <Textarea value={descripcion} onChange={(e) => setDescripcion(e.target.value)} rows={2} placeholder="Descripción" />
        <label className="text-sm">
          Radio: <strong>{radio >= 1000 ? `${radio / 1000} km` : `${radio} m`}</strong>
          <input type="range" min={500} max={20000} step={500} value={radio} onChange={(e) => setRadio(Number(e.target.value))} className="mt-1 w-full" />
        </label>
        <p className="text-xs text-muted-foreground">
          Centro: {app.ubicacion.lat.toFixed(4)}, {app.ubicacion.lng.toFixed(4)}
        </p>
        <Button className="h-14 rounded-2xl bg-red-600 text-lg text-white hover:bg-red-700" onClick={declarar} disabled={!!ocupado || !titulo.trim()}>
          {ocupado === "declarar" ? <Loader2 className="animate-spin" /> : "🚨 Declarar emergencia"}
        </Button>
      </section>

      <section>
        <h2 className="mb-2 font-semibold">Emergencias recientes</h2>
        <ul className="flex flex-col gap-2">
          {lista.map((e) => (
            <li key={e.id} className={cn("flex items-center gap-3 rounded-2xl border p-3", e.activa ? "border-red-300 bg-red-50" : "bg-card")}>
              <div className="min-w-0 flex-1">
                <p className="truncate font-medium">{e.titulo}</p>
                <p className="text-xs text-muted-foreground">
                  {e.tipo} · {e.radio_m / 1000} km · {e.activa ? "ACTIVA" : "cerrada"}
                </p>
              </div>
              {e.activa && (
                <Button variant="outline" size="sm" onClick={() => cerrar(e.id)} disabled={!!ocupado}>
                  {ocupado === e.id ? <Loader2 className="animate-spin" /> : "Cerrar"}
                </Button>
              )}
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}
