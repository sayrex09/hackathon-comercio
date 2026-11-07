import type { NextConfig } from "next";

// CAP_BUILD=1 → sitio estático en /out que se empaqueta dentro de la app Android (Capacitor).
// Sin esa variable es la PWA normal (servidor Next).
const paraApp = process.env.CAP_BUILD === "1";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  ...(paraApp ? { output: "export" as const, trailingSlash: true } : {}),
  // PWA mobile-first, mayormente cliente: render dinámico simple, sin "use cache".
  cacheComponents: false,
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
  images: {
    ...(paraApp ? { unoptimized: true } : {}),
    remotePatterns: [{ protocol: "https", hostname: "**" }],
  },
};

export default nextConfig;
