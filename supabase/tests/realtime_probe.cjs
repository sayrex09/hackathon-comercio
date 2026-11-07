// Sonda Realtime: se suscribe como anon a cambios en publicaciones y respuestas,
// dispara un INSERT/UPDATE vía psql y muestra QUÉ COLUMNAS llegan en el payload.
// No imprime claves. Uso: node supabase/tests/realtime_probe.cjs  (desde la raíz del repo PWA)
const fs = require("fs");
const path = require("path");
const { execSync } = require("child_process");
const root = process.argv[2] || process.cwd();
const { createClient } = require(path.join(root, "node_modules/@supabase/supabase-js"));
const env = Object.fromEntries(
  fs.readFileSync(path.join(root, ".env.local"), "utf8").split("\n")
    .filter((l) => l.includes("=") && !l.startsWith("#"))
    .map((l) => [l.slice(0, l.indexOf("=")).trim(), l.slice(l.indexOf("=") + 1).trim()]),
);
const url = env.NEXT_PUBLIC_SUPABASE_URL;
const key = env.NEXT_PUBLIC_SUPABASE_ANON_KEY || env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY;
const sb = createClient(url, key, { auth: { persistSession: false } });
// Comando fijo sin interpolación; el SQL viaja por stdin (solo UUIDs leídos de la propia BD).
const psql = (q) => execSync(`docker exec -i supabase_db_hackathon-comercio psql -X -q -U postgres -d postgres -At`, { input: q }).toString().trim();

const recibidos = [];
const ch = sb.channel("sonda")
  .on("postgres_changes", { event: "*", schema: "public", table: "publicaciones" }, (p) => recibidos.push(p))
  .subscribe(async (status) => {
    if (status !== "SUBSCRIBED") return;
    await new Promise((r) => setTimeout(r, 1500));
    const autor = psql("select id from public.perfiles order by creado_en limit 1;");
    psql(`insert into public.publicaciones (client_id, autor_id, tipo, titulo, contacto, ubicacion)
          values ('99999999-0000-4000-8000-0000000000ff', '${autor}', 'favor_pide', 'Sonda realtime', '51900000000', public.punto(-12.3, -77.2));`);
    psql(`update public.publicaciones set estado = 'cerrada' where client_id = '99999999-0000-4000-8000-0000000000ff';`);
    await new Promise((r) => setTimeout(r, 4000));
    psql(`delete from public.publicaciones where client_id = '99999999-0000-4000-8000-0000000000ff';`);
    await new Promise((r) => setTimeout(r, 1500));
    for (const p of recibidos) {
      const fila = p.new && Object.keys(p.new).length ? p.new : p.old;
      console.log(p.eventType, "columnas:", Object.keys(fila || {}).sort().join(","),
        "| contacto_expuesto:", !!(fila && fila.contacto), "| ubicacion_expuesta:", !!(fila && fila.ubicacion));
    }
    console.log("eventos:", recibidos.length);
    await sb.removeChannel(ch);
    process.exit(0);
  });
setTimeout(() => { console.log("TIMEOUT eventos:", recibidos.length); process.exit(1); }, 20000);
