"use client";

import * as React from "react";
import { toast } from "sonner";
import { listarFamilia, mejorCoincidencia } from "@/lib/familia";
import { Button } from "@/components/ui/button";
import { borrarRostro, cargarModelos, distancia, embeddingDe, guardarRostro, leerRostros, similitudCoseno, UMBRAL } from "@/lib/rostro";
import { Camera, CheckCircle2, Loader2, ScanFace, Trash2, XCircle } from "lucide-react";

const MUESTRAS = 3;

type Resultado = { dist: number; cos: number; ok: boolean };

export default function RostroPage() {
  const videoRef = React.useRef<HTMLVideoElement>(null);
  const streamRef = React.useRef<MediaStream | null>(null);
  const [camara, setCamara] = React.useState(false);
  const [listo, setListo] = React.useState(false);
  const [ocupado, setOcupado] = React.useState(false);
  const [registrados, setRegistrados] = React.useState(0);
  const [res, setRes] = React.useState<Resultado | null>(null);

  const apagar = React.useCallback(() => {
    streamRef.current?.getTracks().forEach((t) => t.stop());
    streamRef.current = null;
    setCamara(false);
  }, []);

  React.useEffect(() => {
    leerRostros().then((v) => setRegistrados(v.length));
    cargarModelos()
      .then(() => setListo(true))
      .catch(() => toast.error("No se pudieron cargar los modelos de rostro"));
    return apagar;
  }, [apagar]);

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

  async function registrar() {
    if (!videoRef.current) return;
    setOcupado(true);
    setRes(null);
    try {
      const vs: number[][] = [];
      for (let i = 0; i < MUESTRAS; i++) {
        const v = await embeddingDe(videoRef.current);
        if (v) vs.push(v);
        await new Promise((r) => setTimeout(r, 400));
      }
      if (vs.length < 2) return toast.error("No detecto tu rostro. Acércate y mejora la luz.");
      await guardarRostro(vs);
      setRegistrados(vs.length);
      toast.success(`Rostro registrado (${vs.length} muestras) en este dispositivo`);
    } finally {
      setOcupado(false);
    }
  }

  async function buscarFamiliar() {
    if (!videoRef.current) return;
    setOcupado(true);
    try {
      const familia = (await listarFamilia()).filter((f) => f.vectores.length);
      if (!familia.length) return toast.error("Agrega familiares con rostro en Perfil → Mi carga familiar");
      const v = await embeddingDe(videoRef.current);
      if (!v) return toast.error("No detecto ningún rostro");
      const m = mejorCoincidencia(v, familia, Infinity);
      if (m && m.dist < UMBRAL) toast.success(`Coincide con ${m.familiar.nombre} (${m.familiar.parentesco}) · distancia ${m.dist.toFixed(3)}`);
      else toast.error(`No coincide con nadie de tu carga familiar${m ? ` (el más parecido: ${m.familiar.nombre}, distancia ${m.dist.toFixed(3)})` : ""}`);
    } finally {
      setOcupado(false);
    }
  }

  async function verificar() {
    if (!videoRef.current) return;
    setOcupado(true);
    try {
      const guardados = await leerRostros();
      if (!guardados.length) return toast.error("Primero registra tu rostro");
      const v = await embeddingDe(videoRef.current);
      if (!v) return toast.error("No detecto ningún rostro");
      const dist = Math.min(...guardados.map((g) => distancia(g, v)));
      const cos = Math.max(...guardados.map((g) => similitudCoseno(g, v)));
      setRes({ dist, cos, ok: dist < UMBRAL });
    } finally {
      setOcupado(false);
    }
  }

  return (
    <div className="flex flex-col gap-4">
      <div>
        <h1 className="flex items-center gap-2 text-xl font-bold">
          <ScanFace className="size-6" /> Prueba de rostro
        </h1>
        <p className="text-sm text-muted-foreground">
          Convierte tu rostro en un vector de 128 números y lo compara por distancia euclidiana. Todo ocurre en tu navegador; el vector queda solo en este dispositivo. Es un experimento: no tiene detección de vida.
        </p>
      </div>

      <div className="relative aspect-[4/3] overflow-hidden rounded-2xl border bg-black">
        <video ref={videoRef} playsInline muted className="size-full -scale-x-100 object-cover" />
        {!camara && (
          <div className="absolute inset-0 flex items-center justify-center">
            <Button onClick={encender} disabled={!listo} className="h-12 rounded-xl">
              {listo ? <Camera /> : <Loader2 className="animate-spin" />} {listo ? "Activar cámara" : "Cargando modelos…"}
            </Button>
          </div>
        )}
      </div>

      {camara && (
        <div className="grid grid-cols-2 gap-2">
          <Button onClick={registrar} disabled={ocupado} className="h-12 rounded-xl">
            {ocupado ? <Loader2 className="animate-spin" /> : null} Registrar mi rostro
          </Button>
          <Button onClick={verificar} disabled={ocupado || !registrados} variant="outline" className="h-12 rounded-xl">
            Verificar
          </Button>
          <Button onClick={buscarFamiliar} disabled={ocupado} variant="secondary" className="col-span-2 h-12 rounded-xl">
            👨‍👩‍👧 ¿Es de mi familia? (buscar entre mis familiares)
          </Button>
        </div>
      )}

      {res && (
        <div className={`rounded-2xl border p-4 ${res.ok ? "border-emerald-300 bg-emerald-50" : "border-red-300 bg-red-50"}`}>
          <p className="flex items-center gap-2 font-semibold">
            {res.ok ? <CheckCircle2 className="size-5 text-emerald-600" /> : <XCircle className="size-5 text-red-600" />}
            {res.ok ? "Coincide: eres tú" : "No coincide"}
          </p>
          <p className="mt-1 text-sm text-muted-foreground">
            Distancia L2: {res.dist.toFixed(3)} (umbral {UMBRAL}) · Similitud coseno: {res.cos.toFixed(3)}
          </p>
        </div>
      )}

      <div className="flex items-center justify-between text-sm text-muted-foreground">
        <span>{registrados ? `${registrados} muestras guardadas localmente` : "Sin rostro registrado"}</span>
        {registrados > 0 && (
          <Button
            variant="ghost"
            size="sm"
            onClick={async () => {
              await borrarRostro();
              setRegistrados(0);
              setRes(null);
              toast.success("Datos biométricos borrados");
            }}
          >
            <Trash2 /> Borrar
          </Button>
        )}
      </div>
    </div>
  );
}
