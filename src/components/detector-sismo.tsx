"use client";

import * as React from "react";
import { toast } from "sonner";
import { useApp } from "@/components/app-provider";
import { Button } from "@/components/ui/button";
import { abrirAjustesBateria, alProponerSacudida, alTocarNotificacion, estaActivado, fijarActivado, iniciarDetector, leerEstado, simularSacudida, suscribir, type EstadoDetector } from "@/lib/detector-runtime";

const ESPERA_S = 45;

/** Escucha el acelerómetro y, ante una sacudida fuerte, PREGUNTA. Nunca activa nada sin que la persona confirme. */
export function DetectorSismo() {
  const app = useApp();
  const { modoEmergencia, activarEmergenciaLocal } = app;
  const [abierto, setAbierto] = React.useState(false);
  const [seg, setSeg] = React.useState(ESPERA_S);
  const emergenciaRef = React.useRef(modoEmergencia);
  const activarRef = React.useRef(activarEmergenciaLocal);
  React.useEffect(() => {
    activarRef.current = activarEmergenciaLocal;
  }, [activarEmergenciaLocal]);
  React.useEffect(() => {
    emergenciaRef.current = modoEmergencia;
  }, [modoEmergencia]);

  React.useEffect(() => {
    void iniciarDetector();
    const quitarA = alProponerSacudida(() => {
      if (emergenciaRef.current) return; // ya hay emergencia: no molestar
      setSeg(ESPERA_S);
      setAbierto(true);
    });
    // botones de la notificación (app Android en segundo plano): "Sí" = ya confirmó; tocar el cuerpo = mostrar la pregunta
    const quitarN = alTocarNotificacion((accion) => {
      if (emergenciaRef.current) return;
      if (accion === "si") {
        void activarRef.current().then(() => toast.success("Modo emergencia activado en este celular", { description: "Dura 6 horas o hasta que lo termines." }));
      } else {
        setSeg(ESPERA_S);
        setAbierto(true);
      }
    });
    return () => {
      quitarA();
      quitarN();
    };
  }, []);

  // cuenta regresiva: si nadie responde, se descarta (no se activa nada)
  React.useEffect(() => {
    if (!abierto) return;
    const iv = setInterval(() => setSeg((s) => s - 1), 1000);
    return () => clearInterval(iv);
  }, [abierto]);
  React.useEffect(() => {
    if (abierto && seg <= 0) setAbierto(false);
  }, [abierto, seg]);

  if (!abierto) return null;
  return (
    <div role="alertdialog" aria-modal="true" aria-labelledby="sacudida-titulo" className="fixed inset-0 z-[100] flex items-end justify-center bg-black/70 p-4 sm:items-center">
      <div className="w-full max-w-md rounded-2xl bg-white p-5 text-neutral-900 shadow-2xl">
        <p className="text-4xl" aria-hidden>📳</p>
        <h2 id="sacudida-titulo" className="mt-1 text-xl font-bold">¿Sentiste un sismo?</h2>
        <p className="mt-1 text-sm text-neutral-700">
          Este celular detectó una sacudida fuerte y sostenida mientras estaba quieto. Puede ser un sismo, pero también otra vibración.
        </p>
        <p className="mt-2 text-xs text-neutral-600">
          Si confirmas, se activa el modo emergencia <strong>solo en este celular</strong> (SOS, directorio, red cercana). No se avisa a nadie más.
        </p>
        <div className="mt-4 grid gap-2">
          <Button
            size="lg"
            className="h-14 bg-red-700 text-base hover:bg-red-800"
            onClick={async () => {
              setAbierto(false);
              await activarEmergenciaLocal();
              toast.success("Modo emergencia activado en este celular", { description: "Dura 6 horas o hasta que lo termines." });
            }}
          >
            Sí, sentí un sismo
          </Button>
          <Button size="lg" variant="outline" className="h-14 text-base" onClick={() => setAbierto(false)}>
            No fue un sismo ({seg}s)
          </Button>
        </div>
      </div>
    </div>
  );
}

const MOTIVOS: Record<EstadoDetector["motivo"], string> = {
  ok: "Escuchando el acelerómetro.",
  "sin-sensor": "Este dispositivo no tiene acelerómetro (o el navegador no lo expone).",
  apagado: "Apagado.",
  permiso: "Falta el permiso de movimiento (iPhone): activa el detector para pedirlo.",
  "sin-datos": "Esperando datos del sensor…",
  oculto: "App en segundo plano: no se puede escuchar.",
};

/** Panel de Perfil: interruptor, lectura en vivo y prueba. */
export function DetectorSismoPanel() {
  const est = React.useSyncExternalStore(suscribir, leerEstado, leerEstado);
  const [activado, setActivado] = React.useState(true);
  React.useEffect(() => {
    void estaActivado().then(setActivado);
  }, []);

  const nivel = Math.min(1, est.rms / 1.5);
  const nativo = est.nativo;
  return (
    <section className="space-y-3 rounded-xl border border-black/10 bg-white p-4">
      <div className="flex items-start justify-between gap-3">
        <div>
          <h2 className="text-base font-semibold">📳 Detector de sacudidas</h2>
          <p className="text-xs text-neutral-600">Si el celular, apoyado y quieto, siente una sacudida fuerte de varios segundos, te pregunta si es un sismo. No predice sismos ni avisa antes: detecta lo que ya está pasando.{nativo ? " En esta app sigue vigilando en segundo plano y con la pantalla apagada." : ""}</p>
        </div>
        <label className="flex shrink-0 items-center gap-2 text-sm">
          <input
            type="checkbox"
            checked={activado}
            onChange={async (e) => {
              setActivado(e.target.checked);
              await fijarActivado(e.target.checked);
            }}
            className="size-5"
            aria-label="Activar detector de sacudidas"
          />
          Activo
        </label>
      </div>
      {activado && (
        <>
          <p className="text-xs" data-testid="detector-estado">
            {est.activo ? (est.armado ? "🟢 Armado: listo para detectar." : "🟡 Desarmado: el celular se está moviendo o lo acabas de usar. Déjalo quieto ~10 s.") : "⚪ " + MOTIVOS[est.motivo]}
          </p>
          {est.activo && (
            <div className="h-2 overflow-hidden rounded-full bg-neutral-200" role="meter" aria-label="Vibración actual" aria-valuemin={0} aria-valuemax={1.5} aria-valuenow={Number(est.rms.toFixed(2))}>
              <div className="h-full bg-red-600 transition-[width]" style={{ width: `${nivel * 100}%` }} />
            </div>
          )}
        </>
      )}
      {activado && nativo && !est.notificaciones && (
        <p role="alert" className="rounded-md bg-amber-100 p-2 text-xs text-amber-950">
          Las notificaciones de Ayni están desactivadas: en segundo plano no podrá preguntarte. Actívalas en los ajustes del teléfono.
        </p>
      )}
      <ul className="list-disc space-y-0.5 pl-5 text-xs text-neutral-600">
        {nativo ? (
          <li>Segundo plano: hay una notificación fija mientras vigila. Algunos teléfonos (Xiaomi, Huawei, Samsung…) cierran servicios para ahorrar batería: excluye a Ayni del ahorro.</li>
        ) : (
          <li>En el navegador solo funciona con la app abierta en pantalla. En la app Android sigue en segundo plano.</li>
        )}
        <li>Sacudidas débiles se ignoran a propósito; es una función de apoyo, no un sistema oficial.</li>
      </ul>
      <div className="flex flex-wrap gap-2">
        <Button variant="outline" size="sm" onClick={() => simularSacudida()}>
          Probar el aviso (simulacro)
        </Button>
        {nativo && (
          <Button variant="outline" size="sm" onClick={() => void abrirAjustesBateria()}>
            Ajustes de batería
          </Button>
        )}
      </div>
    </section>
  );
}
