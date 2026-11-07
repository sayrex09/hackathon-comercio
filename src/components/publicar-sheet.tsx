"use client";

import * as React from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { Drawer, DrawerContent, DrawerHeader, DrawerTitle, DrawerDescription } from "@/components/ui/drawer";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { useApp } from "@/components/app-provider";
import { publicar } from "@/lib/publicaciones";
import { mensajeError } from "@/lib/supabase";
import { CATEGORIAS, TIPOS, TIPOS_EMERGENCIA, TIPOS_NORMALES, URGENCIAS, type Tipo } from "@/lib/tipos";
import { cn } from "@/lib/utils";
import { MapPin, Loader2, ChevronLeft, WifiOff } from "lucide-react";

/**
 * Publicar en 3 toques:
 *   1) botón [+]  →  2) elegir tipo (+ escribir título)  →  3) [Publicar]
 * En Modo Emergencia solo muestra "Necesito ayuda" / "Ofrezco recurso".
 */
export function PublicarSheet() {
  const app = useApp();
  return (
    <Drawer open={app.publicarAbierto} onOpenChange={(open) => (open ? null : app.cerrarPublicar())} showSwipeHandle>
      <DrawerContent className="max-h-[92dvh]">
        {/* key: cada apertura monta un formulario limpio */}
        <FormularioPublicar key={app.publicarVersion} />
      </DrawerContent>
    </Drawer>
  );
}

function FormularioPublicar() {
  const app = useApp();
  const router = useRouter();
  const [tipo, setTipo] = React.useState<Tipo | null>(app.tipoPreseleccionado);
  const [titulo, setTitulo] = React.useState("");
  const [categoria, setCategoria] = React.useState<string>("otro");
  const [descripcion, setDescripcion] = React.useState("");
  const [precio, setPrecio] = React.useState("");
  const [contacto, setContacto] = React.useState(app.perfil?.telefono ?? "");
  const [urgencia, setUrgencia] = React.useState<1 | 2 | 3>(2);
  const [enviando, setEnviando] = React.useState(false);
  const inputRef = React.useRef<HTMLInputElement>(null);

  React.useEffect(() => {
    if (tipo) setTimeout(() => inputRef.current?.focus(), 150);
  }, [tipo]);

  const tiposVisibles = app.modoEmergencia ? [...TIPOS_EMERGENCIA, ...TIPOS_NORMALES] : TIPOS_NORMALES;
  const info = tipo ? TIPOS[tipo] : null;
  const puedePublicar = !!tipo && titulo.trim().length >= 3 && !enviando && !!app.session;

  async function enviar() {
    if (!tipo || !app.session) return;
    setEnviando(true);
    try {
      const esEmergencia = TIPOS[tipo].emergencia;
      const pub = await publicar(
        {
          tipo,
          titulo,
          categoria,
          descripcion,
          precio_ref: tipo === "servicio" ? precio : null,
          contacto: tipo === "recomendacion" ? null : contacto,
          urgencia: tipo === "emergencia_reporte" ? urgencia : null,
          emergencia_id: esEmergencia ? app.emergencia?.id ?? null : null,
          ubicacion: app.ubicacion,
          radio_m: app.radio_m,
        },
        { id: app.session.user.id, nombre: app.perfil?.nombre ?? "Vecino", verificado: app.perfil?.verificado ?? false },
      );
      app.cerrarPublicar();
      app.bump();
      if (pub.pendiente) {
        toast.info("Sin conexión: guardado. Se publicará solo al volver la señal.", { icon: <WifiOff className="size-4" /> });
      } else {
        toast.success("¡Publicado! Tus vecinos ya pueden verlo.");
      }
      if (esEmergencia) router.push("/emergencia");
    } catch (e) {
      toast.error(mensajeError(e));
    } finally {
      setEnviando(false);
    }
  }

  return (
    <>
      <DrawerHeader className="pb-2">
          <div className="flex items-center gap-2">
            {tipo && !app.tipoPreseleccionado && (
              <Button variant="ghost" size="icon" aria-label="Volver" onClick={() => setTipo(null)}>
                <ChevronLeft />
              </Button>
            )}
            <div>
              <DrawerTitle className="text-lg">{info ? `${info.emoji} ${info.label}` : "¿Qué quieres publicar?"}</DrawerTitle>
              <DrawerDescription className="flex items-center gap-1 text-sm">
                <MapPin className="size-3.5" />
                {app.estadoUbicacion === "gps" ? "Tu ubicación actual" : app.estadoUbicacion === "guardada" ? "Última ubicación conocida" : "Ubicación de referencia (demo)"}
                {!app.online && <span className="ml-1 rounded bg-amber-100 px-1.5 text-amber-900">sin conexión</span>}
              </DrawerDescription>
            </div>
          </div>
        </DrawerHeader>

        <div className="overflow-y-auto px-4 pb-6">
          {/* Toque 2: tipo */}
          {!tipo && (
            <div className="grid grid-cols-2 gap-3">
              {tiposVisibles.map((t) => {
                const i = TIPOS[t];
                return (
                  <button
                    key={t}
                    type="button"
                    onClick={() => setTipo(t)}
                    className={cn(
                      "flex min-h-28 flex-col items-start justify-between rounded-2xl border p-4 text-left shadow-xs transition active:scale-[0.98]",
                      i.color,
                      i.emergencia && "col-span-2 min-h-24 ring-2 ring-red-300",
                    )}
                  >
                    <span className="text-3xl">{i.emoji}</span>
                    <span>
                      <span className="block text-base font-semibold leading-tight">{i.label}</span>
                      <span className="block text-xs opacity-80">{i.descripcion}</span>
                    </span>
                  </button>
                );
              })}
            </div>
          )}

          {/* Formulario mínimo: solo el título es obligatorio */}
          {tipo && info && (
            <form
              className="flex flex-col gap-4"
              onSubmit={(e) => {
                e.preventDefault();
                if (puedePublicar) enviar();
              }}
            >
              <Input
                ref={inputRef}
                value={titulo}
                onChange={(e) => setTitulo(e.target.value)}
                placeholder={info.placeholder}
                maxLength={80}
                autoComplete="off"
                enterKeyHint="send"
                className="h-14 text-lg"
                aria-label="Título"
              />

              <div className="flex flex-wrap gap-2">
                {info.categorias.map((c) => (
                  <button
                    key={c}
                    type="button"
                    onClick={() => setCategoria(c)}
                    className={cn(
                      "rounded-full border px-3 py-2 text-sm transition",
                      categoria === c ? "border-foreground bg-foreground text-background" : "border-border bg-background",
                    )}
                  >
                    {CATEGORIAS[c]?.emoji} {CATEGORIAS[c]?.label ?? c}
                  </button>
                ))}
              </div>

              {tipo === "emergencia_reporte" && (
                <div className="grid grid-cols-3 gap-2">
                  {URGENCIAS.map((u) => (
                    <button
                      key={u.n}
                      type="button"
                      onClick={() => setUrgencia(u.n)}
                      className={cn("rounded-xl border px-2 py-3 text-sm font-medium", u.color, urgencia === u.n ? "ring-2 ring-foreground" : "opacity-70")}
                    >
                      {u.label}
                    </button>
                  ))}
                </div>
              )}

              <Textarea
                value={descripcion}
                onChange={(e) => setDescripcion(e.target.value)}
                placeholder="Detalles (opcional)"
                maxLength={1000}
                rows={2}
                className="text-base"
              />

              {tipo === "servicio" && (
                <Input value={precio} onChange={(e) => setPrecio(e.target.value)} placeholder="Precio referencial, ej. desde S/ 30 (opcional)" className="h-12 text-base" />
              )}
              {tipo !== "recomendacion" && (
                <Input
                  value={contacto}
                  onChange={(e) => setContacto(e.target.value)}
                  placeholder="WhatsApp para contactarte (opcional)"
                  inputMode="tel"
                  className="h-12 text-base"
                />
              )}

              {/* Toque 3 */}
              <Button type="submit" disabled={!puedePublicar} className={cn("h-14 w-full text-lg", info.emergencia && "bg-red-600 text-white hover:bg-red-700")}>
                {enviando ? <Loader2 className="animate-spin" /> : info.emergencia ? "Enviar ahora" : "Publicar"}
              </Button>
              {!app.session && <p className="text-center text-sm text-muted-foreground">Conectando tu sesión…</p>}
            </form>
          )}
        </div>
    </>
  );
}
