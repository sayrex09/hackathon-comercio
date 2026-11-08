"use client";

import * as React from "react";
import type { Session } from "@supabase/supabase-js";
import { toast } from "sonner";
import { supabase } from "@/lib/supabase";
import { kvGet, kvSet } from "@/lib/db";
import { pedirGPS, UBICACION_DEMO, type Ubicacion } from "@/lib/geo";
import { alCambiar, apagarNearby, encenderNearby, esNativo, iniciarRedCercana } from "@/lib/red-cercana";
import { contarPendientes, emergenciaActivaEn, recursosEmergencia, sincronizar, type Emergencia } from "@/lib/publicaciones";
import type { Tipo } from "@/lib/tipos";
import { borrarEmergenciaLocal, comoEmergencia, guardarEmergenciaLocal, leerEmergenciaLocal, type EmergenciaLocal } from "@/lib/sismo-local";

export interface Perfil {
  id: string;
  nombre: string;
  avatar_url: string | null;
  telefono: string | null;
  rol: "vecino" | "moderador";
  verificado: boolean;
}

export type EstadoUbicacion = "cargando" | "gps" | "guardada" | "demo" | "denegada";

export interface AppState {
  // sesión
  session: Session | null;
  perfil: Perfil | null;
  cargandoSesion: boolean;
  recargarPerfil: () => Promise<void>;
  // ubicación
  ubicacion: Ubicacion;
  estadoUbicacion: EstadoUbicacion;
  actualizarUbicacion: () => Promise<void>;
  fijarUbicacion: (u: Ubicacion, estado?: EstadoUbicacion) => Promise<void>;
  radio_m: number;
  setRadio: (m: number) => void;
  // red
  /** conectividad REAL (no solo navigator.onLine): se cae sola si el servidor es inalcanzable */
  online: boolean;
  /** momento (ms) en que se detectó la caída, o null si hay conexión */
  sinConexionDesde: number | null;
  pendientes: number;
  sincronizarAhora: () => Promise<void>;
  // emergencia
  /** la del servidor (oficial) o, si no hay, la que la persona activó en este celular */
  emergencia: Emergencia | null;
  modoEmergencia: boolean;
  revisarEmergencia: () => Promise<void>;
  /** el usuario confirmó una sacudida: modo emergencia local (sin servidor), 6 h */
  activarEmergenciaLocal: () => Promise<void>;
  terminarEmergenciaLocal: () => Promise<void>;
  // publicar
  publicarAbierto: boolean;
  /** cambia en cada apertura → remonta el formulario limpio */
  publicarVersion: number;
  tipoPreseleccionado: Tipo | null;
  abrirPublicar: (tipo?: Tipo) => void;
  cerrarPublicar: () => void;
  // versión de datos (para refrescar listas tras publicar/sincronizar)
  version: number;
  bump: () => void;
}

const Ctx = React.createContext<AppState | null>(null);

export function useApp(): AppState {
  const c = React.useContext(Ctx);
  if (!c) throw new Error("useApp debe usarse dentro de <AppProvider>");
  return c;
}

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [session, setSession] = React.useState<Session | null>(null);
  const [perfil, setPerfil] = React.useState<Perfil | null>(null);
  const [cargandoSesion, setCargandoSesion] = React.useState(true);

  const [ubicacion, setUbicacion] = React.useState<Ubicacion>(UBICACION_DEMO);
  const [estadoUbicacion, setEstadoUbicacion] = React.useState<EstadoUbicacion>("cargando");
  const [radio_m, setRadioState] = React.useState(1000);

  const [online, setOnline] = React.useState(true);
  const [sinConexionDesde, setSinConexionDesde] = React.useState<number | null>(null);
  const onlineRef = React.useRef(true);
  const [pendientes, setPendientes] = React.useState(0);

  const [emergenciaServidor, setEmergencia] = React.useState<Emergencia | null>(null);
  const [local, setLocal] = React.useState<EmergenciaLocal | null>(null);
  const emergencia = React.useMemo<Emergencia | null>(() => emergenciaServidor ?? (local ? comoEmergencia(local) : null), [emergenciaServidor, local]);

  const [publicarAbierto, setPublicarAbierto] = React.useState(false);
  const [publicarVersion, setPublicarVersion] = React.useState(0);
  const [tipoPreseleccionado, setTipoPre] = React.useState<Tipo | null>(null);

  const [version, setVersion] = React.useState(0);
  const bump = React.useCallback(() => setVersion((v) => v + 1), []);

  // ---------------- sesión (anónima automática)
  const recargarPerfil = React.useCallback(async () => {
    const { data: s } = await supabase().auth.getSession();
    const uid = s.session?.user.id;
    if (!uid) {
      setPerfil(null);
      return;
    }
    // El teléfono ya no es legible por columna pública: el perfil propio llega por RPC.
    // Fallback a la consulta directa mientras la migración de privacidad no esté aplicada.
    const viaRpc = await supabase().rpc("mi_perfil").maybeSingle();
    const { data } = viaRpc.error
      ? await supabase().from("perfiles").select("id, nombre, avatar_url, telefono, rol, verificado").eq("id", uid).maybeSingle()
      : viaRpc;
    if (data) {
      setPerfil(data as Perfil);
      await kvSet("perfil", data);
    } else {
      const cache = await kvGet<Perfil>("perfil");
      if (cache && cache.id === uid) setPerfil(cache);
    }
  }, []);

  React.useEffect(() => {
    let activo = true;
    const sb = supabase();
    (async () => {
      try {
        const { data } = await sb.auth.getSession();
        let ses = data.session;
        if (!ses && navigator.onLine) {
          const { data: anon, error } = await sb.auth.signInAnonymously();
          if (error) console.warn("No se pudo crear sesión anónima", error.message);
          ses = anon?.session ?? null;
        }
        if (!activo) return;
        setSession(ses);
        await recargarPerfil();
      } finally {
        if (activo) setCargandoSesion(false);
      }
    })();
    const { data: sub } = sb.auth.onAuthStateChange((_ev, ses) => {
      setSession(ses);
      recargarPerfil();
    });
    return () => {
      activo = false;
      sub.subscription.unsubscribe();
    };
  }, [recargarPerfil]);

  // ---------------- ubicación
  const fijarUbicacion = React.useCallback(async (u: Ubicacion, estado: EstadoUbicacion = "gps") => {
    setUbicacion(u);
    setEstadoUbicacion(estado);
    await kvSet("ubicacion", { ...u, estado, en: Date.now() });
  }, []);

  const actualizarUbicacion = React.useCallback(async () => {
    try {
      const u = await pedirGPS();
      await fijarUbicacion(u, "gps");
    } catch {
      const guardada = await kvGet<Ubicacion & { estado: EstadoUbicacion }>("ubicacion");
      if (guardada) {
        setUbicacion({ lat: guardada.lat, lng: guardada.lng });
        setEstadoUbicacion(guardada.estado === "gps" ? "guardada" : guardada.estado);
      } else {
        setUbicacion(UBICACION_DEMO);
        setEstadoUbicacion("denegada");
      }
    }
  }, [fijarUbicacion]);

  React.useEffect(() => {
    (async () => {
      const guardada = await kvGet<Ubicacion & { estado: EstadoUbicacion }>("ubicacion");
      if (guardada) {
        setUbicacion({ lat: guardada.lat, lng: guardada.lng });
        setEstadoUbicacion(guardada.estado === "gps" ? "guardada" : guardada.estado);
      }
      const r = await kvGet<number>("radio_m");
      if (r) setRadioState(r);
      // el GPS solo se pide si ya se completó el tutorial (ahí se pide permiso)
      const tutorial = await kvGet<boolean>("tutorial_visto");
      if (tutorial) await actualizarUbicacion();
      else if (!guardada) setEstadoUbicacion("demo");
    })();
  }, [actualizarUbicacion]);

  const setRadio = React.useCallback((m: number) => {
    setRadioState(m);
    kvSet("radio_m", m);
  }, []);

  // ---------------- red + sincronización
  const refrescarPendientes = React.useCallback(async () => setPendientes(await contarPendientes()), []);

  const sincronizarAhora = React.useCallback(async () => {
    const r = await sincronizar();
    await refrescarPendientes();
    if (r.enviadas > 0) bump();
  }, [refrescarPendientes, bump]);

  // Modo offline AUTOMÁTICO: si se cae el internet (terremoto, corte, antena saturada) la app lo detecta sola,
  // sin esperar a que el navegador avise: sondea al servidor y, tras 2 fallos seguidos, pasa a modo sin conexión.
  const fijarOnline = React.useCallback(
    (v: boolean) => {
      if (onlineRef.current === v) return;
      onlineRef.current = v;
      setOnline(v);
      setSinConexionDesde(v ? null : Date.now());
      if (v) {
        toast.success("Conexión recuperada: enviando lo pendiente");
        sincronizarAhora();
      } else {
        toast.warning("Sin conexión: modo offline activado. Todo se guarda en tu celular.", { duration: 8000 });
      }
    },
    [sincronizarAhora],
  );

  React.useEffect(() => {
    let fallos = 0;
    let activo = true;
    const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
    async function sondear() {
      if (!activo) return;
      let ok = navigator.onLine;
      if (ok && url) {
        const ctl = new AbortController();
        const t = setTimeout(() => ctl.abort(), 4000);
        try {
          await fetch(`${url}/auth/v1/health`, { mode: "no-cors", cache: "no-store", signal: ctl.signal });
        } catch {
          ok = false;
        } finally {
          clearTimeout(t);
        }
      }
      if (!activo) return;
      fallos = ok ? 0 : fallos + 1;
      if (ok) fijarOnline(true);
      else if (fallos >= 2) fijarOnline(false);
      refrescarPendientes();
      if (ok) sincronizarAhora();
    }
    const on = () => sondear();
    const off = () => {
      fallos = 2;
      fijarOnline(false);
    };
    window.addEventListener("online", on);
    window.addEventListener("offline", off);
    if (!navigator.onLine) off();
    refrescarPendientes();
    sondear();
    const t = setInterval(sondear, 8000);
    return () => {
      activo = false;
      window.removeEventListener("online", on);
      window.removeEventListener("offline", off);
      clearInterval(t);
    };
  }, [fijarOnline, refrescarPendientes, sincronizarAhora]);

  // red cercana: oyentes de SOS (BroadcastChannel / puente Nearby nativo); al llegar uno, refresca las listas
  React.useEffect(() => {
    const parar = iniciarRedCercana();
    const quitar = alCambiar(bump);
    return () => {
      parar();
      quitar();
    };
  }, [bump]);

  // Nearby (Bluetooth / Wi-Fi Direct) se enciende SOLO cuando hace falta —sin internet o con emergencia activa— para cuidar la batería
  React.useEffect(() => {
    if (!esNativo()) return;
    if (!online || !!emergencia) void encenderNearby();
    else void apagarNearby();
  }, [online, emergencia]);

  // la cola cambia al publicar / reportar / sincronizar
  React.useEffect(() => {
    refrescarPendientes();
  }, [version, refrescarPendientes]);

  // sincroniza en cuanto haya sesión
  React.useEffect(() => {
    if (session) sincronizarAhora();
  }, [session, sincronizarAhora]);

  // ---------------- emergencia (consulta + realtime)
  const revisarEmergencia = React.useCallback(async () => {
    try {
      const { emergencia: e } = await emergenciaActivaEn(ubicacion);
      setEmergencia(e);
    } catch (e) {
      console.warn("emergencia", e);
    }
  }, [ubicacion]);

  React.useEffect(() => {
    if (estadoUbicacion === "cargando") return;
    revisarEmergencia();
    // precarga del directorio de emergencia para uso offline
    recursosEmergencia(ubicacion).catch(() => {});
  }, [estadoUbicacion, ubicacion, revisarEmergencia]);

  React.useEffect(() => {
    if (!session) return;
    const canal = supabase()
      .channel("emergencias")
      .on("postgres_changes", { event: "*", schema: "public", table: "emergencias" }, () => revisarEmergencia())
      .subscribe();
    return () => {
      supabase().removeChannel(canal);
    };
  }, [session, revisarEmergencia]);

  // ---------------- emergencia local (la persona confirmó una sacudida en su celular)
  React.useEffect(() => {
    let vivo = true;
    const cargar = () => leerEmergenciaLocal().then((e) => vivo && setLocal(e));
    cargar();
    const iv = setInterval(cargar, 60_000); // expira sola a las 6 h
    return () => {
      vivo = false;
      clearInterval(iv);
    };
  }, []);
  const activarEmergenciaLocal = React.useCallback(async () => {
    setLocal(await guardarEmergenciaLocal(ubicacion));
  }, [ubicacion]);
  const terminarEmergenciaLocal = React.useCallback(async () => {
    await borrarEmergenciaLocal();
    setLocal(null);
  }, []);

  // ---------------- publicar
  const abrirPublicar = React.useCallback((tipo?: Tipo) => {
    setTipoPre(tipo ?? null);
    setPublicarVersion((v) => v + 1);
    setPublicarAbierto(true);
  }, []);
  const cerrarPublicar = React.useCallback(() => setPublicarAbierto(false), []);

  const value = React.useMemo<AppState>(
    () => ({
      session,
      perfil,
      cargandoSesion,
      recargarPerfil,
      ubicacion,
      estadoUbicacion,
      actualizarUbicacion,
      fijarUbicacion,
      radio_m,
      setRadio,
      online,
      sinConexionDesde,
      pendientes,
      sincronizarAhora,
      emergencia,
      modoEmergencia: !!emergencia,
      revisarEmergencia,
      activarEmergenciaLocal,
      terminarEmergenciaLocal,
      publicarAbierto,
      publicarVersion,
      tipoPreseleccionado,
      abrirPublicar,
      cerrarPublicar,
      version,
      bump,
    }),
    [session, perfil, cargandoSesion, recargarPerfil, ubicacion, estadoUbicacion, actualizarUbicacion, fijarUbicacion, radio_m, setRadio, online, sinConexionDesde, pendientes, sincronizarAhora, emergencia, revisarEmergencia, activarEmergenciaLocal, terminarEmergenciaLocal, publicarAbierto, publicarVersion, tipoPreseleccionado, abrirPublicar, cerrarPublicar, version, bump],
  );

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}
