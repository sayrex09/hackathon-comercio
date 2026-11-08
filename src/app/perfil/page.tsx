"use client";

import * as React from "react";
import Link from "next/link";
import { toast } from "sonner";
import { useApp } from "@/components/app-provider";
import { DetectorSismoPanel } from "@/components/detector-sismo";
import { FamiliaSeccion } from "@/components/familia-seccion";
import { VerificarCuenta } from "@/components/verificar-cuenta";
import { PublicacionCard } from "@/components/publicacion-card";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { db, type Publicacion } from "@/lib/db";
import { supabase, mensajeError } from "@/lib/supabase";
import { RADIOS } from "@/lib/tipos";
import { BadgeCheck, LocateFixed, RefreshCw, ShieldAlert } from "lucide-react";

export default function PerfilPage() {
  const app = useApp();
  const [verificar, setVerificar] = React.useState(false);
  const [mias, setMias] = React.useState<Publicacion[]>([]);
  const [nombre, setNombre] = React.useState("");
  const [telefono, setTelefono] = React.useState("");

  React.useEffect(() => {
    setNombre(app.perfil?.nombre ?? "");
    setTelefono(app.perfil?.telefono ?? "");
  }, [app.perfil]);

  React.useEffect(() => {
    (async () => {
      const uid = app.session?.user.id;
      if (!uid) return;
      // mis publicaciones: pendientes locales + lo que haya en caché/servidor
      const locales = await db.publicaciones.filter((p) => p.autor_id === uid).toArray();
      setMias(locales.sort((a, b) => (a.pendiente === b.pendiente ? b.creado_en.localeCompare(a.creado_en) : a.pendiente ? -1 : 1)));
    })();
  }, [app.session, app.version, app.pendientes]);

  async function guardar() {
    if (!app.session) return;
    const { error } = await supabase().from("perfiles").update({ nombre: nombre.trim() || "Vecino", telefono: telefono.trim() || null }).eq("id", app.session.user.id);
    if (error) toast.error(mensajeError(error));
    else {
      toast.success("Perfil guardado");
      app.recargarPerfil();
    }
  }

  const esAnonimo = !!app.session?.user.is_anonymous;

  return (
    <div className="flex flex-col gap-5">
      <section className="rounded-2xl border bg-card p-4">
        <div className="flex items-center gap-3">
          <div className="flex size-14 items-center justify-center rounded-full bg-emerald-100 text-2xl">{app.perfil?.nombre?.[0]?.toUpperCase() ?? "👤"}</div>
          <div className="min-w-0 flex-1">
            <p className="truncate text-lg font-semibold">{app.perfil?.nombre ?? "Vecino"}</p>
            <p className="flex items-center gap-1 text-sm text-muted-foreground">
              {app.perfil?.verificado ? (
                <>
                  <BadgeCheck className="size-4 text-sky-600" /> Vecino verificado {app.perfil.rol === "moderador" && "· Moderador"}
                </>
              ) : (
                <>
                  <ShieldAlert className="size-4 text-amber-600" /> Sin verificar
                </>
              )}
            </p>
          </div>
        </div>
        {esAnonimo ? (
          <Button className="mt-3 h-12 w-full rounded-xl" onClick={() => setVerificar(true)}>
            Verificar mi cuenta
          </Button>
        ) : (
          <Button
            variant="outline"
            className="mt-3 h-11 w-full rounded-xl"
            onClick={async () => {
              await supabase().auth.signOut();
              await db.publicaciones.filter((p) => !!p.pendiente).delete();
              await db.outbox.clear();
              await db.acciones.clear();
              window.location.href = "/";
            }}
          >
            Cerrar sesión
          </Button>
        )}
        <div className="mt-4 flex flex-col gap-2">
          <Input value={nombre} onChange={(e) => setNombre(e.target.value)} placeholder="Tu nombre" className="h-12 text-base" />
          <Input value={telefono} onChange={(e) => setTelefono(e.target.value)} placeholder="WhatsApp (ej. 999 000 000)" inputMode="tel" className="h-12 text-base" />
          <Button variant="outline" className="h-11 rounded-xl" onClick={guardar} disabled={!app.session}>
            Guardar
          </Button>
        </div>
      </section>

      <FamiliaSeccion />
      <DetectorSismoPanel />

      <section className="rounded-2xl border bg-card p-4">
        <h2 className="mb-2 font-semibold">Mi zona</h2>
        <p className="text-sm text-muted-foreground">
          {app.estadoUbicacion === "gps" ? "Ubicación actual del GPS" : app.estadoUbicacion === "guardada" ? "Última ubicación conocida" : "Ubicación de referencia (demo)"} ·{" "}
          {app.ubicacion.lat.toFixed(4)}, {app.ubicacion.lng.toFixed(4)}
        </p>
        <div className="mt-2 flex flex-wrap items-center gap-2">
          <Button variant="outline" size="sm" className="rounded-full" onClick={() => app.actualizarUbicacion()}>
            <LocateFixed /> Actualizar GPS
          </Button>
          <select value={app.radio_m} onChange={(e) => app.setRadio(Number(e.target.value))} className="h-8 rounded-full border bg-background px-3 text-sm">
            {RADIOS.map((r) => (
              <option key={r.m} value={r.m}>
                Radio {r.label}
              </option>
            ))}
          </select>
        </div>
      </section>

      <section className="rounded-2xl border bg-card p-4">
        <div className="flex items-center justify-between">
          <h2 className="font-semibold">Pendientes de enviar</h2>
          <Button variant="ghost" size="sm" onClick={() => app.sincronizarAhora()} disabled={!app.online}>
            <RefreshCw /> Sincronizar
          </Button>
        </div>
        <p className="text-sm text-muted-foreground">
          {app.pendientes === 0 ? "Todo enviado ✅" : `${app.pendientes} ${app.pendientes === 1 ? "elemento" : "elementos"} en cola. Se envían solos al volver la conexión.`}
        </p>
      </section>

      <section>
        <h2 className="mb-2 font-semibold">Mis publicaciones</h2>
        {mias.length === 0 ? (
          <p className="text-sm text-muted-foreground">Aún no publicas nada. Toca el + para empezar.</p>
        ) : (
          <ul className="flex flex-col gap-3">
            {mias.map((p) => (
              <li key={p.id}>
                <PublicacionCard p={p} compacta />
              </li>
            ))}
          </ul>
        )}
      </section>

      <Link href="/rostro" className="rounded-2xl border bg-card p-4 text-center font-medium">
        🧑‍🦱 Prueba de reconocimiento facial (experimental)
      </Link>

      {app.perfil?.rol === "moderador" && (
        <Link href="/admin" className="rounded-2xl border border-red-200 bg-red-50 p-4 text-center font-medium text-red-900">
          🚨 Panel de moderación (declarar emergencia)
        </Link>
      )}

      <VerificarCuenta open={verificar} onOpenChange={setVerificar} motivo="Con una cuenta verificada puedes avalar vecinos y conservar tus publicaciones si cambias de celular." />
    </div>
  );
}
