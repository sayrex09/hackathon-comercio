-- Al cerrar una emergencia, su tablero (reportes y recursos) también se cierra.
-- Antes quedaban en estado 'activa' y reaparecían en el tablero de la siguiente emergencia.
-- SECURITY DEFINER: el moderador debe poder cerrar publicaciones de otros vecinos (RLS solo
-- deja editar al autor). El permiso se valida explícitamente con es_moderador().

create or replace function public.cerrar_emergencia(p_id uuid)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.es_moderador() then
    raise exception 'Solo un moderador puede cerrar una emergencia' using errcode = '42501';
  end if;
  update public.emergencias set activa = false, cerrado_en = now() where id = p_id;
  update public.publicaciones
     set estado = 'cerrada'
   where emergencia_id = p_id
     and estado in ('activa', 'en_atencion');
end $$;

revoke all on function public.cerrar_emergencia(uuid) from public, anon;
grant execute on function public.cerrar_emergencia(uuid) to authenticated;

-- datos existentes: cerrar publicaciones de emergencias ya cerradas
update public.publicaciones p
   set estado = 'cerrada'
  from public.emergencias e
 where e.id = p.emergencia_id
   and not e.activa
   and p.estado in ('activa', 'en_atencion');
