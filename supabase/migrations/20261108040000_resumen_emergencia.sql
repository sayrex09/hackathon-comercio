-- =====================================================================
-- Ayni · Resumen de una emergencia para el panel de moderación.
--
-- La pantalla «Emergencia activa» muestra cuántos SOS siguen abiertos,
-- cuántos no tienen respuesta, cuántos tienen ayuda en camino y cuántos
-- voluntarios hay. La caché del cliente no guarda las respuestas de los
-- reportes, y pedirlas una por una exigiría una consulta por cada SOS.
--
-- SECURITY INVOKER: las columnas que usa ya son legibles para `authenticated`
-- y no necesita más privilegios que quien la llama. Solo devuelve totales. El
-- permiso se comprueba con es_moderador() (42501).
--
-- Una respuesta del propio autor no cuenta como ayuda: si no, un SOS sin
-- atender aparecería como atendido.
--
-- Rollback: supabase/rollback/20261108040000_resumen_emergencia.down.sql
-- Prueba:   supabase/tests/resumen_emergencia.test.sql
-- =====================================================================

create or replace function public.resumen_emergencia(p_id uuid)
returns table (
  sos_activos   integer,
  sin_respuesta integer,
  en_camino     integer,
  voluntarios   integer
)
language plpgsql stable security invoker set search_path = public as $$
begin
  if not public.es_moderador() then
    raise exception 'Solo un moderador puede ver el resumen de una emergencia'
      using errcode = '42501';
  end if;

  return query
  with reportes as (
    select p.id, p.autor_id, p.estado in ('activa', 'en_atencion') as abierto
      from public.publicaciones p
     where p.emergencia_id = p_id
       and p.tipo = 'emergencia_reporte'
  ),
  ayuda as (
    select r.publicacion_id, r.usuario_id, r.tipo
      from public.respuestas r
      join reportes x on x.id = r.publicacion_id
     where r.tipo in ('ofrezco_ayuda', 'voy_en_camino')
       and r.usuario_id <> x.autor_id
  )
  select
    (select count(*) from reportes x where x.abierto)::integer,
    (select count(*) from reportes x
      where x.abierto
        and not exists (select 1 from ayuda a where a.publicacion_id = x.id))::integer,
    (select count(*) from reportes x
      where x.abierto
        and exists (select 1 from ayuda a
                     where a.publicacion_id = x.id
                       and a.tipo = 'voy_en_camino'))::integer,
    (select count(distinct a.usuario_id) from ayuda a)::integer;
end $$;

revoke all on function public.resumen_emergencia(uuid) from public, anon;
grant execute on function public.resumen_emergencia(uuid) to authenticated;
