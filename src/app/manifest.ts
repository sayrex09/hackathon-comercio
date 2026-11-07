import type { MetadataRoute } from "next";

export const dynamic = "force-static";

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: "Ayni · Red vecinal",
    short_name: "Ayni",
    description: "Servicios avalados por vecinos, favores sin dinero y red de apoyo en emergencias. Funciona sin internet.",
    start_url: "/",
    scope: "/",
    display: "standalone",
    orientation: "portrait",
    background_color: "#ffffff",
    theme_color: "#059669",
    lang: "es",
    categories: ["social", "lifestyle", "utilities"],
    icons: [
      { src: "/icons/icon-192.png", sizes: "192x192", type: "image/png", purpose: "any" },
      { src: "/icons/icon-512.png", sizes: "512x512", type: "image/png", purpose: "any" },
      { src: "/icons/icon-512-maskable.png", sizes: "512x512", type: "image/png", purpose: "maskable" },
    ],
    shortcuts: [
      { name: "Publicar", url: "/?publicar=1", icons: [{ src: "/icons/icon-192.png", sizes: "192x192" }] },
      { name: "Emergencia", url: "/emergencia", icons: [{ src: "/icons/icon-192.png", sizes: "192x192" }] },
    ],
  };
}
