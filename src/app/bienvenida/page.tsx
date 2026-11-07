"use client";

import * as React from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { useApp } from "@/components/app-provider";
import { Button } from "@/components/ui/button";
import { kvSet } from "@/lib/db";
import { cn } from "@/lib/utils";
import { ChevronRight, LocateFixed, Loader2 } from "lucide-react";

const SLIDES = [
  {
    emoji: "🤲",
    titulo: "Ayni: hoy por ti, mañana por mí",
    texto: "Lo que necesitas está a unas cuadras: servicios avalados por tus vecinos, favores sin dinero y una red que se activa cuando pasa algo.",
    detalle: ["🛠️ Servicios con Visto Bueno Vecinal", "🤝 Cadena de favores sin dinero", "🆘 Red de apoyo en emergencias"],
  },
  {
    emoji: "👆",
    titulo: "Publica en 3 toques",
    texto: "Toca el botón verde (+), elige qué quieres publicar, escribe una línea y listo. Tu ubicación se agrega sola.",
    detalle: ["1️⃣ Botón +", "2️⃣ Elige: servicio, favor, recomendación", "3️⃣ Publicar"],
  },
  {
    emoji: "📶",
    titulo: "Funciona sin internet",
    texto: "Si no hay señal, tus publicaciones se guardan en el celular y se envían solas al reconectar. El directorio de emergencia siempre está disponible.",
    detalle: ["⏳ Pendiente de enviar → se envía solo", "📞 Bomberos, SAMU, albergues: siempre a mano"],
  },
  {
    emoji: "🚨",
    titulo: "Si hay una emergencia, la app cambia",
    texto: "Cuando se declara una emergencia en tu zona, Ayni se pone en rojo: SOS en 3 toques, vecinos que necesitan ayuda y recursos cerca de ti.",
    detalle: ["🆘 Reporta en 3 toques", "🚶 'Voy en camino' avisa a todos", "💧 Ofrece agua, techo, medicinas"],
  },
];

export default function BienvenidaPage() {
  return (
    <React.Suspense>
      <Bienvenida />
    </React.Suspense>
  );
}

function Bienvenida() {
  const app = useApp();
  const router = useRouter();
  const params = useSearchParams();
  const desdeApp = params.get("desde") === "app";
  const [i, setI] = React.useState(0);
  const [pidiendo, setPidiendo] = React.useState(false);
  const ultima = i === SLIDES.length - 1;
  const s = SLIDES[i];

  async function terminar(conGPS: boolean) {
    setPidiendo(true);
    await kvSet("tutorial_visto", true);
    if (conGPS) await app.actualizarUbicacion();
    setPidiendo(false);
    router.replace("/");
  }

  return (
    <div className="flex min-h-dvh flex-col bg-gradient-to-b from-emerald-50 to-background">
      <div className="mx-auto flex w-full max-w-lg flex-1 flex-col px-6 pt-10 pb-8">
        <div className="flex items-center justify-between">
          <div className="flex gap-1.5" aria-label={`Paso ${i + 1} de ${SLIDES.length}`}>
            {SLIDES.map((_, k) => (
              <span key={k} className={cn("h-1.5 rounded-full transition-all", k === i ? "w-6 bg-emerald-600" : "w-1.5 bg-emerald-200")} />
            ))}
          </div>
          <button type="button" className="text-sm text-muted-foreground" onClick={() => (desdeApp ? router.back() : terminar(true))}>
            {desdeApp ? "Cerrar" : "Saltar"}
          </button>
        </div>

        <div className="flex flex-1 flex-col justify-center gap-4 py-8">
          <div className="text-7xl">{s.emoji}</div>
          <h1 className="text-3xl font-bold leading-tight tracking-tight">{s.titulo}</h1>
          <p className="text-lg text-muted-foreground">{s.texto}</p>
          <ul className="flex flex-col gap-2">
            {s.detalle.map((d) => (
              <li key={d} className="rounded-xl bg-background/80 px-4 py-3 text-base shadow-xs">
                {d}
              </li>
            ))}
          </ul>
        </div>

        {!ultima ? (
          <Button className="h-14 rounded-2xl text-lg" onClick={() => setI(i + 1)}>
            Siguiente <ChevronRight />
          </Button>
        ) : desdeApp ? (
          <Button className="h-14 rounded-2xl text-lg" onClick={() => router.back()}>
            Entendido
          </Button>
        ) : (
          <div className="flex flex-col gap-2">
            <Button className="h-14 rounded-2xl text-lg" onClick={() => terminar(true)} disabled={pidiendo}>
              {pidiendo ? <Loader2 className="animate-spin" /> : <LocateFixed />} Usar mi ubicación y empezar
            </Button>
            <Button variant="ghost" className="h-12 rounded-2xl" onClick={() => terminar(false)} disabled={pidiendo}>
              Empezar sin ubicación
            </Button>
            <p className="text-center text-xs text-muted-foreground">Solo usamos tu ubicación para mostrarte lo que está cerca. Los pedidos de ayuda se muestran de forma aproximada a los demás.</p>
          </div>
        )}
      </div>
    </div>
  );
}
