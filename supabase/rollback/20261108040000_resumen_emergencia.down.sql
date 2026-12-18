-- Rollback de 20261108040000: retira el resumen de emergencia. No guarda
-- datos propios, así que no se pierde nada. Si se aplicó con
-- `supabase migration up`, borrar también la fila version = '20261108040000'
-- de supabase_migrations.schema_migrations.
drop function if exists public.resumen_emergencia(uuid);
