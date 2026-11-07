"use client";

import * as React from "react";
import { toast } from "sonner";
import { useApp } from "@/components/app-provider";
import { Button } from "@/components/ui/button";
import type { SOSRed } from "@/lib/db";
import { alCambiar, apagarNearby, encenderNearby, estadoNearby, sosRecibidos } from "@/lib/red-cercana";
import { haceCuanto } from "@/lib/geo";

/** Emergencias → Red cercana: los SOS saltan de celular a celular por Nearby (Bluetooth / Wi-Fi Direct / hotspot), sin internet. */
export function RedCercanaPanel() {
  const app = useApp();
  const [filas, setFilas] = React.useState<SOSRed[]>([]);
  const [est, setEst] = React.useState(estadoNearby());
  const [ocupado, setOcupado] = React.useState(false);

  React.useEffect(() => alCambiar(() => setEst({ ...estadoNearby() })), []);
  React.useEffect(() => {
    sosRecibidos().then(setFilas);
  }, [app.version]);

  const recibidos = filas.filter((f) => !f.propio);

  async function alternar() {
    setOcupado(true);
    if (est.activo) await apagarNearby();
    else if (!(await encenderNearby())) toast.error(estadoNearby().error ?? "No se pudo activar la red cercana");
    setOcupado(false);
  }

  return (
    <section className="rounded-2xl border border-indigo-200 bg-indigo-50/60 p-4">
      <h2 className="font-semibold">📡 Red cercana (sin internet)</h2>
      {est.nativo ? (
        <>
          <p className="text-sm">
            {est.activo ? `✅ Activa · ${est.conectados} ${est.conectados === 1 ? "celular conectado" : "celulares conectados"} · ${est.descubiertos} a la vista` : "⏸️ Apagada"}
          </p>
          <p className="text-xs text-muted-foreground">
            Tu SOS salta de celular en celular por Bluetooth / Wi-Fi Direct (hasta 6 saltos). Se enciende sola si se cae el internet o hay una emergencia.
          </p>
          {est.error && <p className="mt-1 text-xs text-red-700">{est.error}</p>}
          <Button size="sm" variant="outline" className="mt-2" disabled={ocupado} onClick={alternar}>
            {est.activo ? "Apagar" : "Activar ahora"}
          </Button>
        </>
      ) : (
        <p className="text-xs text-muted-foreground">
          Esta función usa Bluetooth / Wi-Fi Direct y solo está disponible en la <b>app Android de Ayni</b>. En el navegador los SOS siguen funcionando con internet.
        </p>
      )}
      <p className="mt-2 text-xs text-muted-foreground">
        {recibidos.length ? `${recibidos.length} SOS recibidos por la red (último ${haceCuanto(new Date(recibidos[0].recibido_en).toISOString())}). Sin verificar por el servidor.` : "Aún no has recibido SOS por la red cercana."}
      </p>
    </section>
  );
}
