"use client";

import * as React from "react";
import { toast } from "sonner";
import { Drawer, DrawerContent, DrawerHeader, DrawerTitle, DrawerDescription } from "@/components/ui/drawer";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { useApp } from "@/components/app-provider";
import { supabase, mensajeError } from "@/lib/supabase";
import { Loader2, ShieldCheck } from "lucide-react";

/**
 * Convierte la sesión anónima en cuenta verificada SIN perder lo publicado:
 *  - Google: linkIdentity (requiere "manual linking" habilitado en Supabase)
 *  - Correo + contraseña: updateUser sobre el usuario anónimo
 */
export function VerificarCuenta({ open, onOpenChange, motivo }: { open: boolean; onOpenChange: (o: boolean) => void; motivo?: string }) {
  const app = useApp();
  const [email, setEmail] = React.useState("");
  const [pass, setPass] = React.useState("");
  const [nombre, setNombre] = React.useState(app.perfil?.nombre && app.perfil.nombre !== "Vecino" ? app.perfil.nombre : "");
  const [cargando, setCargando] = React.useState<"google" | "email" | null>(null);
  const [modo, setModo] = React.useState<"crear" | "entrar">("crear");

  async function conGoogle() {
    setCargando("google");
    try {
      const redirectTo = `${window.location.origin}${window.location.pathname}`;
      const { error } = await supabase().auth.linkIdentity({ provider: "google", options: { redirectTo } });
      if (error) throw error;
    } catch (e) {
      toast.error(mensajeError(e));
      setCargando(null);
    }
  }

  async function conCorreo(e: React.FormEvent) {
    e.preventDefault();
    setCargando("email");
    try {
      const sb = supabase();
      if (modo === "entrar") {
        // cuenta existente (otro celular, moderador de la demo): reemplaza la sesión anónima
        const { error } = await sb.auth.signInWithPassword({ email: email.trim(), password: pass });
        if (error) throw error;
        await app.recargarPerfil();
        toast.success("¡Bienvenido de vuelta!");
        onOpenChange(false);
        return;
      }
      const { error } = await sb.auth.updateUser({ email: email.trim(), password: pass, data: { full_name: nombre.trim() || undefined } });
      if (error) throw error;
      // refresca la sesión para que el JWT ya no sea anónimo
      await sb.auth.refreshSession();
      if (nombre.trim()) await sb.from("perfiles").update({ nombre: nombre.trim() }).eq("id", app.session!.user.id);
      await app.recargarPerfil();
      toast.success("¡Cuenta verificada! Ya puedes avalar a tus vecinos.");
      onOpenChange(false);
    } catch (err) {
      toast.error(mensajeError(err));
    } finally {
      setCargando(null);
    }
  }

  return (
    <Drawer open={open} onOpenChange={onOpenChange} showSwipeHandle>
      <DrawerContent>
        <DrawerHeader>
          <DrawerTitle className="flex items-center gap-2 text-lg">
            <ShieldCheck className="size-5 text-emerald-600" /> Verifica que eres vecino
          </DrawerTitle>
          <DrawerDescription>{motivo ?? "Para avalar a un vecino necesitamos una cuenta verificada. Es un solo paso y conservas tus publicaciones."}</DrawerDescription>
        </DrawerHeader>
        <div className="flex flex-col gap-4 px-4 pb-8">
          <Button type="button" variant="outline" className="h-12 text-base" onClick={conGoogle} disabled={!!cargando}>
            {cargando === "google" ? <Loader2 className="animate-spin" /> : <GoogleIcon />}
            Continuar con Google
          </Button>
          <div className="flex items-center gap-3 text-xs text-muted-foreground">
            <span className="h-px flex-1 bg-border" /> o con tu correo <span className="h-px flex-1 bg-border" />
          </div>
          <form className="flex flex-col gap-3" onSubmit={conCorreo}>
            {modo === "crear" && <Input value={nombre} onChange={(e) => setNombre(e.target.value)} placeholder="Tu nombre" autoComplete="name" className="h-12 text-base" />}
            <Input value={email} onChange={(e) => setEmail(e.target.value)} type="email" placeholder="correo@ejemplo.com" autoComplete="email" required className="h-12 text-base" />
            <Input
              value={pass}
              onChange={(e) => setPass(e.target.value)}
              type="password"
              placeholder="Contraseña (mín. 6)"
              autoComplete={modo === "crear" ? "new-password" : "current-password"}
              minLength={6}
              required
              className="h-12 text-base"
            />
            <Button type="submit" className="h-12 text-base" disabled={!!cargando}>
              {cargando === "email" ? <Loader2 className="animate-spin" /> : modo === "crear" ? "Verificar" : "Iniciar sesión"}
            </Button>
            <button type="button" className="text-center text-sm text-muted-foreground underline" onClick={() => setModo(modo === "crear" ? "entrar" : "crear")}>
              {modo === "crear" ? "¿Ya tienes cuenta? Iniciar sesión" : "¿Nuevo? Verificar esta sesión"}
            </button>
          </form>
        </div>
      </DrawerContent>
    </Drawer>
  );
}

function GoogleIcon() {
  return (
    <svg viewBox="0 0 24 24" className="size-5" aria-hidden>
      <path fill="#4285F4" d="M23.5 12.3c0-.8-.1-1.6-.2-2.3H12v4.5h6.5c-.3 1.5-1.1 2.7-2.4 3.6v3h3.9c2.3-2.1 3.5-5.2 3.5-8.8z" />
      <path fill="#34A853" d="M12 24c3.2 0 6-1.1 8-2.9l-3.9-3c-1.1.7-2.5 1.2-4.1 1.2-3.1 0-5.8-2.1-6.7-5H1.3v3.1C3.3 21.3 7.3 24 12 24z" />
      <path fill="#FBBC05" d="M5.3 14.3c-.3-.7-.4-1.5-.4-2.3s.1-1.6.4-2.3V6.6H1.3C.5 8.2 0 10 0 12s.5 3.8 1.3 5.4l4-3.1z" />
      <path fill="#EA4335" d="M12 4.8c1.8 0 3.3.6 4.6 1.8l3.4-3.4C18 1.2 15.2 0 12 0 7.3 0 3.3 2.7 1.3 6.6l4 3.1c.9-2.9 3.6-4.9 6.7-4.9z" />
    </svg>
  );
}
