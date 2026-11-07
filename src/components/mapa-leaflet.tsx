"use client";

import * as React from "react";
import Link from "next/link";
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import { MapContainer, TileLayer, Marker, Popup, Circle, useMap } from "react-leaflet";
import type { Publicacion } from "@/lib/db";
import type { Ubicacion } from "@/lib/geo";
import { formatoDistancia } from "@/lib/geo";
import { TIPOS } from "@/lib/tipos";

const COLORES: Record<string, string> = {
  servicio: "#0369a1",
  recomendacion: "#b45309",
  favor_pide: "#be123c",
  favor_ofrece: "#047857",
  emergencia_reporte: "#dc2626",
  emergencia_recurso: "#c2410c",
};

function iconoDe(p: Publicacion) {
  return L.divIcon({
    className: "",
    html: `<div class="ayni-pin" style="color:${COLORES[p.tipo]}">${TIPOS[p.tipo].emoji}</div>`,
    iconSize: [36, 36],
    iconAnchor: [18, 18],
    popupAnchor: [0, -18],
  });
}

const iconoYo = L.divIcon({ className: "", html: '<div class="ayni-pin-yo"></div>', iconSize: [18, 18], iconAnchor: [9, 9] });

function Recentrar({ centro }: { centro: Ubicacion }) {
  const map = useMap();
  React.useEffect(() => {
    map.setView([centro.lat, centro.lng]);
  }, [centro.lat, centro.lng, map]);
  return null;
}

export default function MapaLeaflet({ centro, radio_m, items }: { centro: Ubicacion; radio_m: number; items: Publicacion[] }) {
  const zoom = radio_m <= 500 ? 16 : radio_m <= 1000 ? 15 : radio_m <= 3000 ? 14 : 12;
  return (
    <MapContainer center={[centro.lat, centro.lng]} zoom={zoom} className="h-full w-full" zoomControl={false} attributionControl>
      <TileLayer attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>' url="https://tile.openstreetmap.org/{z}/{x}/{y}.png" />
      <Recentrar centro={centro} />
      <Circle center={[centro.lat, centro.lng]} radius={radio_m} pathOptions={{ color: "#2563eb", weight: 1, fillOpacity: 0.05 }} />
      <Marker position={[centro.lat, centro.lng]} icon={iconoYo} />
      {items.map((p) => (
        <Marker key={p.id} position={[p.lat, p.lng]} icon={iconoDe(p)}>
          <Popup>
            <div className="min-w-40">
              <p className="text-xs">{TIPOS[p.tipo].emoji} {TIPOS[p.tipo].corto}</p>
              <p className="font-semibold leading-tight">{p.titulo}</p>
              <p className="text-xs text-neutral-600">
                {formatoDistancia(p.distancia_m)}
                {p.avales > 0 ? ` · 👍 ${p.avales}` : ""}
              </p>
              <Link href={`/p?id=${p.id}`} className="mt-1 inline-block text-sm font-medium text-emerald-700 underline">
                Ver
              </Link>
            </div>
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
}
