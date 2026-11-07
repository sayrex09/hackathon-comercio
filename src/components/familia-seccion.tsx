"use client";

import * as React from "react";
import Link from "next/link";
import { toast } from "sonner";
import { useApp } from "@/components/app-provider";
import { Button } from "@/components/ui/button";
import type { Familiar } from "@/lib/db";
import { listarFamilia, marcarEncontrado, reportarDesaparecido, telefonoGuardado } from "@/lib/familia";
import { mensajeError } from "@/lib/supabase";
import { haceCuanto } from "@/lib/geo";
import { Loader2, UserPlus, WifiOff } from "lucide-react";

/** Perfil → Mi carga familiar: SOS "Persona desaparecida" en 2 toques, también sin internet. */
export function FamiliaSeccion() {
  const app = useApp();
  const [lista, setLista] = React.useState<Familiar[]>([]);
  const [confirmar, setConfirmar] = React.useState<string | null>(null);
  const [ocupado, setOcupado] = React.useState<string | null>(null);

  const recargar = React.useCallback(() => listarFamilia().then(setLista), []);
  React.useEffect(() => {
    recargar();
  }, [recargar, app.version]);

  async function reportar(f: Familiar) {
    if (!app.session) return toast.error("Aún no hay sesión. Abre la app una vez con internet.");
    setOcupado(f.id);
    try {
      const r = await reportarDesaparecido(f, {
        ubicacion: app.ubicacion,
        radio_m: app.radio_m,
        emergencia_id: app.emergencia?.id ?? null,
        autor: { id: app.session.user.id, nombre: app.perfil?.nombre ?? "Vecino", verificado: app.perfil?.verificado ?? false },
        telefono: app.perfil?.telefono ?? (await telefonoGuardado()),
      });
      setConfirmar(null);
      app.bump();
      recargar();
      if (r.pendiente) toast.info(`SOS guardado: se enviará solo al volver la señal.`, { icon: <WifiOff className="size-4" /> });
      else toast.success(`SOS publicado: tus vecinos ya ven que ${f.nombre} desapareció.`);
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  async function encontrado(f: Familiar) {
    setOcupado(f.id);
    try {
      const r = await marcarEncontrado(f);
      app.bump();
      recargar();
      toast.success(r.encolado ? `${f.nombre} apareció. Se avisará a los vecinos al volver la señal.` : `¡Qué alivio! El SOS de ${f.nombre} se cerró.`);
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setOcupado(null);
    }
  }

  return (
    <section className="rounded-2xl border bg-card p-4">
      <div className="flex items-center justify-between">
        <h2 className="font-semibold">👨‍👩‍👧 Mi carga familiar</h2>
        <Link href="/familia" className="inline-flex items-center gap-1 text-sm font-medium text-emerald-700">
          <UserPlus className="size-4" /> {lista.length ? "Administrar" : "Agregar"}
        </Link>
      </div>
      {lista.length === 0 ? (
        <p className="mt-1 text-sm text-muted-foreground">
          Registra a tus hijos o familiares. Si alguien se pierde, publicas un SOS en 2 toques (también sin internet) y los vecinos lo ven en Emergencias → Necesitan ayuda.
        </p>
      ) : (
        <ul className="mt-3 flex flex-col gap-2">
          {lista.map((f) => {
            const perdido = !!f.desaparecido_desde;
            return (
              <li key={f.id} className={`rounded-xl border p-3 ${perdido ? "border-red-300 bg-red-50" : "bg-background"}`}>
                <div className="flex items-center gap-3">
                  {f.foto ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img src={f.foto} alt="" className="size-11 rounded-full object-cover" />
                  ) : (
                    <span className="flex size-11 items-center justify-center rounded-full bg-muted text-lg">👤</span>
                  )}
                  <div className="min-w-0 flex-1">
                    <p className="truncate font-semibold">{f.nombre}</p>
                    <p className="text-xs text-muted-foreground">
                      {f.parentesco}
                      {f.edad != null ? ` · ${f.edad} años` : ""}
                      {perdido && f.desaparecido_desde ? ` · 🆘 SOS ${haceCuanto(f.desaparecido_desde)}` : ""}
                    </p>
                  </div>
                  {perdido ? (
                    <Button size="sm" className="h-10 rounded-xl bg-emerald-600 text-white hover:bg-emerald-700" disabled={ocupado === f.id} onClick={() => encontrado(f)}>
                      {ocupado === f.id ? <Loader2 className="animate-spin" /> : "✅ Ya apareció"}
                    </Button>
                  ) : confirmar === f.id ? (
                    <Button size="sm" className="h-10 rounded-xl bg-red-600 text-white hover:bg-red-700" disabled={ocupado === f.id} onClick={() => reportar(f)}>
                      {ocupado === f.id ? <Loader2 className="animate-spin" /> : "Confirmar SOS"}
                    </Button>
                  ) : (
                    <Button size="sm" variant="outline" className="h-10 rounded-xl border-red-300 text-red-700" onClick={() => setConfirmar(f.id)}>
                      🆘 Se perdió
                    </Button>
                  )}
                </div>
                {confirmar === f.id && !perdido && (
                  <p className="mt-2 text-xs text-red-800">
                    Se publicará un SOS de “vida en riesgo” con el nombre, la edad y las señas (sin foto) en tu zona. <button className="underline" onClick={() => setConfirmar(null)}>Cancelar</button>
                  </p>
                )}
              </li>
            );
          })}
        </ul>
      )}
    </section>
  );
}
