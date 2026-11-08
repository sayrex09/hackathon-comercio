"use client";

import * as React from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { useApp } from "@/components/app-provider";
import { DetectorSismo } from "@/components/detector-sismo";
import { PublicarSheet } from "@/components/publicar-sheet";
import { esEmergenciaLocal } from "@/lib/sismo-local";
import { cn } from "@/lib/utils";
import { Home, Map, Wrench, HeartHandshake, Siren, Plus, WifiOff, Wifi, CircleHelp, User, Loader2 } from "lucide-react";

const TABS = [
  { href: "/", label: "Inicio", Icon: Home },
  { href: "/mapa", label: "Mapa", Icon: Map },
  { href: "/servicios", label: "Servicios", Icon: Wrench },
  { href: "/muro", label: "Favores", Icon: HeartHandshake },
  { href: "/emergencia", label: "SOS", Icon: Siren },
];

const SIN_SHELL = ["/bienvenida"];

export function AppShell({ children }: { children: React.ReactNode }) {
  const app = useApp();
  const pathname = usePathname();
  const sinShell = SIN_SHELL.some((p) => pathname.startsWith(p));

  if (sinShell) return <>{children}</>;

  return (
    <div className={cn("flex min-h-dvh flex-col", app.modoEmergencia && "bg-red-50/40")}>
      <header
        className={cn(
          "sticky top-0 z-30 border-b bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/80",
          app.modoEmergencia && "border-red-200 bg-red-600 text-white supports-[backdrop-filter]:bg-red-600",
        )}
      >
        <div className="mx-auto flex h-14 max-w-lg items-center gap-2 px-4">
          <Link href="/" className="flex items-center gap-2 font-bold">
            <span className="text-xl" aria-hidden>
              🤲
            </span>
            <span className="text-lg tracking-tight">Ayni</span>
          </Link>
          <EstadoConexion />
          <div className="ml-auto flex items-center gap-1">
            <Link href="/bienvenida?desde=app" aria-label="Tutorial" className="rounded-full p-2 hover:bg-black/5">
              <CircleHelp className="size-5" />
            </Link>
            <Link href="/perfil" aria-label="Mi perfil" className="rounded-full p-2 hover:bg-black/5">
              <User className="size-5" />
            </Link>
          </div>
        </div>
        {app.modoEmergencia && app.emergencia && pathname !== "/emergencia" && (
          <Link href="/emergencia" className="block bg-red-700 px-4 py-2 text-center text-sm font-medium text-white">
            🚨 Emergencia activa: {app.emergencia.titulo} — toca para ver el tablero
          </Link>
        )}
        {esEmergenciaLocal(app.emergencia) && (
          <div className="flex items-center justify-between gap-2 bg-red-900 px-4 py-1 text-xs text-white">
            <span>Activada por ti en este celular (sin confirmación oficial)</span>
            <button type="button" onClick={() => void app.terminarEmergenciaLocal()} className="rounded border border-white/60 px-2 py-0.5 font-semibold">
              Terminar
            </button>
          </div>
        )}
      </header>

      {!app.online && (
        <div role="status" className="border-b border-amber-300 bg-amber-100 px-4 py-2 text-center text-sm text-amber-950">
          <p className="font-semibold">📵 Modo sin conexión (automático)</p>
          <p className="text-xs">
            Lo que publiques se guarda y se envía solo al volver la señal{app.pendientes > 0 ? ` (${app.pendientes} en cola)` : ""}.{" "}
            <Link href="/emergencia?p=directorio" className="font-semibold underline">Directorio</Link> ·{" "}
            <Link href="/perfil" className="font-semibold underline">Mi familia</Link>
          </p>
        </div>
      )}

      <main className="mx-auto w-full max-w-lg flex-1 px-4 pt-4 pb-28">{children}</main>
      <DetectorSismo />

      {/* FAB: toque 1 de "publicar en 3 toques" */}
      <button
        type="button"
        onClick={() => app.abrirPublicar()}
        aria-label="Publicar"
        className={cn(
          "fixed right-4 bottom-20 z-40 flex size-16 items-center justify-center rounded-full text-white shadow-lg transition active:scale-95",
          app.modoEmergencia ? "bg-red-600" : "bg-emerald-600",
        )}
        style={{ bottom: "calc(5rem + env(safe-area-inset-bottom))" }}
      >
        <Plus className="size-8" strokeWidth={2.5} />
      </button>

      <nav
        className="fixed inset-x-0 bottom-0 z-30 border-t bg-background/95 backdrop-blur"
        style={{ paddingBottom: "env(safe-area-inset-bottom)" }}
        aria-label="Navegación principal"
      >
        <ul className="mx-auto flex max-w-lg justify-around">
          {TABS.map(({ href, label, Icon }) => {
            const activo = href === "/" ? pathname === "/" : pathname.startsWith(href);
            const esSOS = href === "/emergencia";
            return (
              <li key={href} className="flex-1">
                <Link
                  href={href}
                  aria-current={activo ? "page" : undefined}
                  className={cn(
                    "flex h-16 flex-col items-center justify-center gap-0.5 text-xs font-medium text-muted-foreground",
                    activo && "text-foreground",
                    esSOS && app.modoEmergencia && "text-red-600",
                  )}
                >
                  <Icon className={cn("size-6", activo && "stroke-[2.5]")} />
                  {label}
                </Link>
              </li>
            );
          })}
        </ul>
      </nav>

      <PublicarSheet />
    </div>
  );
}

function EstadoConexion() {
  const app = useApp();
  if (app.online && app.pendientes === 0) return <span className="sr-only">Conectado</span>;
  return (
    <button
      type="button"
      onClick={() => app.sincronizarAhora()}
      className={cn(
        "inline-flex items-center gap-1 rounded-full px-2 py-1 text-xs font-medium",
        app.online ? "bg-amber-100 text-amber-900" : "bg-neutral-200 text-neutral-800",
      )}
      title={app.online ? "Enviando pendientes" : "Sin conexión"}
    >
      {app.online ? <Wifi className="size-3.5" /> : <WifiOff className="size-3.5" />}
      {app.online ? "Enviando" : "Sin conexión"}
      {app.pendientes > 0 && <span className="rounded-full bg-background px-1.5 text-[10px]">{app.pendientes}</span>}
      {app.online && app.pendientes > 0 && <Loader2 className="size-3 animate-spin" />}
    </button>
  );
}
