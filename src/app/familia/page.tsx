"use client";

import * as React from "react";
import Link from "next/link";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { agregarFamiliar, listarFamilia, miniaturaDe, PARENTESCOS, quitarFamiliar } from "@/lib/familia";
import type { Familiar } from "@/lib/db";
import { cargarModelos, embeddingDe } from "@/lib/rostro";
import { cn } from "@/lib/utils";
import { Camera, ChevronLeft, Loader2, Trash2, UserPlus } from "lucide-react";

const MUESTRAS = 3;

export default function FamiliaPage() {
  const videoRef = React.useRef<HTMLVideoElement>(null);
  const streamRef = React.useRef<MediaStream | null>(null);
  const [lista, setLista] = React.useState<Familiar[]>([]);
  const [nombre, setNombre] = React.useState("");
  const [parentesco, setParentesco] = React.useState(PARENTESCOS[0]);
  const [edad, setEdad] = React.useState("");
  const [senas, setSenas] = React.useState("");
  const [camara, setCamara] = React.useState(false);
  const [listo, setListo] = React.useState(false);
  const [ocupado, setOcupado] = React.useState(false);
  const [foto, setFoto] = React.useState<string | null>(null);
  const [vectores, setVectores] = React.useState<number[][]>([]);

  const recargar = React.useCallback(() => listarFamilia().then(setLista), []);

  const apagar = React.useCallback(() => {
    streamRef.current?.getTracks().forEach((t) => t.stop());
    streamRef.current = null;
    setCamara(false);
  }, []);

  React.useEffect(() => {
    recargar();
    cargarModelos().then(() => setListo(true)).catch(() => toast.error("No se pudieron cargar los modelos de rostro"));
    return apagar;
  }, [recargar, apagar]);

  async function encender() {
    try {
      const s = await navigator.mediaDevices.getUserMedia({ video: { facingMode: "user", width: 640, height: 480 }, audio: false });
      streamRef.current = s;
      setCamara(true);
      requestAnimationFrame(() => {
        if (videoRef.current) {
          videoRef.current.srcObject = s;
          videoRef.current.play();
        }
      });
    } catch {
      toast.error("No pude acceder a la cámara (necesita HTTPS o localhost y permiso)");
    }
  }

  async function capturar() {
    if (!videoRef.current) return;
    setOcupado(true);
    try {
      const vs: number[][] = [];
      for (let i = 0; i < MUESTRAS; i++) {
        const v = await embeddingDe(videoRef.current);
        if (v) vs.push(v);
        await new Promise((r) => setTimeout(r, 350));
      }
      if (vs.length < 2) return toast.error("No detecto el rostro. Acércalo y mejora la luz.");
      setVectores(vs);
      setFoto(miniaturaDe(videoRef.current));
      apagar();
      toast.success(`Rostro capturado (${vs.length} muestras). Queda solo en este celular.`);
    } finally {
      setOcupado(false);
    }
  }

  async function guardar() {
    await agregarFamiliar({ nombre, parentesco, edad: edad ? Number(edad) : null, senas, foto, vectores });
    toast.success(`${nombre.trim()} agregado a tu carga familiar`);
    setNombre("");
    setEdad("");
    setSenas("");
    setFoto(null);
    setVectores([]);
    recargar();
  }

  const puede = nombre.trim().length >= 2 && !ocupado;

  return (
    <div className="flex flex-col gap-4">
      <div>
        <Link href="/perfil" className="mb-1 inline-flex items-center gap-1 text-sm text-muted-foreground">
          <ChevronLeft className="size-4" /> Perfil
        </Link>
        <h1 className="flex items-center gap-2 text-xl font-bold">
          <UserPlus className="size-6" /> Agregar a mi carga familiar
        </h1>
        <p className="text-sm text-muted-foreground">
          Hijos, adultos mayores o quien dependa de ti. Los datos, la foto y el vector del rostro se guardan <b>solo en este celular</b>; si alguien se pierde, el SOS que se publica no lleva foto ni vector.
        </p>
      </div>

      <div className="flex flex-col gap-3 rounded-2xl border bg-card p-4">
        <Input value={nombre} onChange={(e) => setNombre(e.target.value)} placeholder="Nombre (ej. Mateo)" maxLength={40} className="h-12 text-base" aria-label="Nombre" />
        <div className="flex flex-wrap gap-2">
          {PARENTESCOS.map((p) => (
            <button
              key={p}
              type="button"
              onClick={() => setParentesco(p)}
              className={cn("rounded-full border px-3 py-2 text-sm", parentesco === p ? "border-foreground bg-foreground text-background" : "bg-background")}
            >
              {p}
            </button>
          ))}
        </div>
        <Input value={edad} onChange={(e) => setEdad(e.target.value.replace(/\D/g, "").slice(0, 3))} placeholder="Edad (opcional)" inputMode="numeric" className="h-12 text-base" aria-label="Edad" />
        <Textarea value={senas} onChange={(e) => setSenas(e.target.value)} placeholder="Señas: ropa de hoy, lunares, medicinas… (opcional)" maxLength={300} rows={2} className="text-base" aria-label="Señas" />

        <div className="relative aspect-[4/3] overflow-hidden rounded-2xl border bg-black">
          <video ref={videoRef} playsInline muted className="size-full -scale-x-100 object-cover" />
          {!camara && foto && (
            // eslint-disable-next-line @next/next/no-img-element
            <img src={foto} alt="Foto capturada" className="absolute inset-0 size-full object-cover" />
          )}
          {!camara && (
            <div className="absolute inset-0 flex items-end justify-center p-3">
              <Button onClick={encender} disabled={!listo} variant="secondary" className="h-11 rounded-xl">
                {listo ? <Camera /> : <Loader2 className="animate-spin" />} {foto ? "Repetir foto del rostro" : listo ? "Activar cámara (opcional)" : "Cargando modelos…"}
              </Button>
            </div>
          )}
        </div>
        {camara && (
          <Button onClick={capturar} disabled={ocupado} className="h-12 rounded-xl">
            {ocupado && <Loader2 className="animate-spin" />} Capturar rostro
          </Button>
        )}
        <p className="text-xs text-muted-foreground">
          {vectores.length ? `✅ ${vectores.length} vectores listos (solo local)` : "Sin rostro: se podrá reportar igual, pero no se podrá reconocer con la cámara."}
        </p>
        <Button onClick={guardar} disabled={!puede} className="h-12 rounded-xl">
          Guardar familiar
        </Button>
      </div>

      <section>
        <h2 className="mb-2 font-semibold">En mi carga ({lista.length})</h2>
        {lista.length === 0 && <p className="text-sm text-muted-foreground">Aún no agregas a nadie.</p>}
        <ul className="flex flex-col gap-2">
          {lista.map((f) => (
            <li key={f.id} className="flex items-center gap-3 rounded-2xl border bg-card p-3">
              {f.foto ? (
                // eslint-disable-next-line @next/next/no-img-element
                <img src={f.foto} alt="" className="size-12 rounded-full object-cover" />
              ) : (
                <span className="flex size-12 items-center justify-center rounded-full bg-muted text-xl">👤</span>
              )}
              <div className="min-w-0 flex-1">
                <p className="truncate font-semibold">{f.nombre}</p>
                <p className="text-xs text-muted-foreground">
                  {f.parentesco}
                  {f.edad != null ? ` · ${f.edad} años` : ""} · {f.vectores.length ? "con rostro" : "sin rostro"}
                </p>
              </div>
              <Button
                variant="ghost"
                size="icon"
                aria-label={`Quitar a ${f.nombre}`}
                onClick={async () => {
                  await quitarFamiliar(f.id);
                  recargar();
                }}
              >
                <Trash2 />
              </Button>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}
