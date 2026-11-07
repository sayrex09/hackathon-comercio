"use client";

import * as React from "react";
import { Capacitor } from "@capacitor/core";

/** Registra el service worker (public/sw.js). */
export function SWRegister() {
  React.useEffect(() => {
    if (!("serviceWorker" in navigator)) return;
    if (Capacitor.isNativePlatform()) return; // en la app Android los archivos ya van dentro del APK
    if (process.env.NODE_ENV !== "production" && process.env.NEXT_PUBLIC_SW_DEV !== "1") return;
    const onLoad = () => {
      const url = process.env.NODE_ENV === "production" ? "/sw.js" : "/sw.js?dev=1";
      navigator.serviceWorker.register(url, { scope: "/" }).catch((e) => console.warn("SW no registrado", e));
    };
    if (document.readyState === "complete") onLoad();
    else window.addEventListener("load", onLoad, { once: true });
  }, []);
  return null;
}
