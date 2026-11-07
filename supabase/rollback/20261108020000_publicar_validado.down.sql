-- Rollback de 20261108020000: `publicar` vuelve a la versión de
-- 20261107190000_privacidad_y_permisos.sql (sin validación AY01x) y se borra
-- la lista de categorías. Si se aplicó con `supabase migration up`, borrar
-- también la fila version = '20261108020000' de
-- supabase_migrations.schema_migrations.
create or replace function public.publicar(
  p_client_id     uuid,
  p_tipo          text,
  p_titulo        text,
  p_lat           double precision,
  p_lng           double precision,
  p_categoria     text default 'otro',
  p_descripcion   text default null,
  p_precio_ref    text default null,
  p_contacto      text default null,
  p_radio_m       integer default 1000,
  p_urgencia      smallint default null,
  p_emergencia_id uuid default null,
  p_imagen_url    text default null
)
returns public.publicaciones
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_uid uuid := auth.uid();
  v_row public.publicaciones;
begin
  if v_uid is null then
    raise exception 'No autenticado' using errcode = '42501';
  end if;

  insert into public.publicaciones (
    client_id, autor_id, tipo, categoria, titulo, descripcion, precio_ref, contacto,
    ubicacion, radio_m, urgencia, emergencia_id, imagen_url)
  values (
    p_client_id, v_uid, p_tipo, coalesce(p_categoria, 'otro'), trim(p_titulo), nullif(trim(coalesce(p_descripcion, '')), ''),
    p_precio_ref, p_contacto, public.punto(p_lat, p_lng), coalesce(p_radio_m, 1000),
    p_urgencia, p_emergencia_id, p_imagen_url)
  on conflict (client_id) do update
    set titulo = excluded.titulo,
        descripcion = excluded.descripcion
    where public.publicaciones.autor_id = v_uid
  returning * into v_row;

  return v_row;
end $$;

drop table if exists privado.categorias_publicacion;
