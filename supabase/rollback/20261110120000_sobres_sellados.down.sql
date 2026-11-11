-- Rollback de 20261110120000: retira el buzón de sobres sellados. Se pierden
-- los sobres que nadie recogió todavía (como mucho 24 h de mensajes). Si se
-- aplicó con `supabase migration up`, borrar también la fila
-- version = '20261110120000' de supabase_migrations.schema_migrations.
drop function if exists public.borrar_sobres(uuid[], text[]);
drop function if exists public.recoger_sobres(text[]);
drop function if exists public.dejar_sobres(jsonb);
drop table if exists public.sobres_sellados;
