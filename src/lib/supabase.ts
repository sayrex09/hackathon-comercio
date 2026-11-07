import { createClient, type SupabaseClient } from "@supabase/supabase-js";

let cliente: SupabaseClient | null = null;

/** Cliente Supabase del navegador (sesión persistida en localStorage → sobrevive offline). */
export function supabase(): SupabaseClient {
  if (cliente) return cliente;
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) {
    throw new Error("Faltan NEXT_PUBLIC_SUPABASE_URL / NEXT_PUBLIC_SUPABASE_ANON_KEY (ver .env.example)");
  }
  cliente = createClient(url, key, {
    auth: {
      persistSession: true,
      autoRefreshToken: true,
      detectSessionInUrl: true,
      flowType: "pkce",
    },
  });
  return cliente;
}

/** true si el error parece de red (sin conexión / servidor inalcanzable). */
export function esErrorDeRed(e: unknown): boolean {
  if (typeof navigator !== "undefined" && !navigator.onLine) return true;
  const msg = (e as { message?: string })?.message ?? String(e);
  return /fetch|network|Failed to|NetworkError|ECONNREFUSED|Load failed|timeout/i.test(msg);
}

/** Mensaje amable a partir de un error de Supabase/PostgREST. */
export function mensajeError(e: unknown): string {
  if (esErrorDeRed(e)) return "Sin conexión. Lo intentaremos de nuevo cuando vuelva la señal.";
  const err = e as { message?: string; code?: string; details?: string };
  switch (err?.code) {
    case "AY001":
      return "Verifica tu cuenta para avalar a un vecino.";
    case "AY003":
      return "No puedes avalar tu propia publicación.";
    case "AY004":
      return "Solo vecinos de la zona (a menos de 3 km) pueden avalar.";
    case "42501":
      return "No tienes permiso para hacer eso.";
  }
  return err?.message || "Algo salió mal. Inténtalo de nuevo.";
}
