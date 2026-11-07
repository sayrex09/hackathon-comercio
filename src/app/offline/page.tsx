import Link from "next/link";

export default function OfflinePage() {
  return (
    <div className="flex flex-col items-center gap-3 py-16 text-center">
      <div className="text-6xl">📶</div>
      <h1 className="text-2xl font-bold">Sin conexión</h1>
      <p className="max-w-xs text-muted-foreground">Esta pantalla aún no está guardada en tu celular. Lo que ya viste y el directorio de emergencia sí funcionan sin internet.</p>
      <Link href="/" className="mt-2 rounded-2xl bg-emerald-600 px-5 py-3 font-medium text-white">
        Ir al inicio
      </Link>
      <Link href="/emergencia" className="rounded-2xl border px-5 py-3 font-medium">
        Directorio de emergencia
      </Link>
    </div>
  );
}
