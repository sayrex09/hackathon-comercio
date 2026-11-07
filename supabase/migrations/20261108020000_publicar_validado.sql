-- =====================================================================
-- Ayni 2.0 · publicar con plantillas: validación del servidor (RF-07, RNF-03)
--
-- La app permite publicar sin escribir (tipo → categoría → plantilla). El
-- servidor no confía en eso y valida en `publicar` (misma firma, permisos y
-- comportamiento de idempotencia por client_id):
--   AY014 tipo inexistente
--   AY010 categoría que no corresponde al tipo
--   AY011 título vacío o fuera de 3–80 (antes: 23514/23502 sin mensaje claro)
--   AY012 teléfono con formato inválido (se normalizan espacios, guiones,
--         paréntesis y puntos: «987 654-321» → «987654321»)
--   AY013 precio > 40 caracteres · AY015 detalle > 1000
-- El título también se normaliza (espacios repetidos → uno).
--
-- privado.categorias_publicacion es la lista tipo↔categoría del catálogo de
-- la app (lib/features/community/domain/catalogo.dart). Un test de Dart
-- compara ambas listas para que no se desincronicen.
--
-- Rollback: supabase/rollback/20261108020000_publicar_validado.down.sql
-- Prueba:   supabase/tests/dry_run.sh  (transacción con ROLLBACK, solo local)
-- =====================================================================

create table if not exists privado.categorias_publicacion (
  tipo      text not null,
  categoria text not null,
  primary key (tipo, categoria)
);
revoke all on privado.categorias_publicacion from public, anon, authenticated;

insert into privado.categorias_publicacion (tipo, categoria) values
  ('servicio', 'gasfiteria'),
  ('servicio', 'electricidad'),
  ('servicio', 'carpinteria'),
  ('servicio', 'cerrajeria'),
  ('servicio', 'mascotas'),
  ('servicio', 'clases'),
  ('servicio', 'limpieza'),
  ('servicio', 'comida'),
  ('servicio', 'salud'),
  ('servicio', 'otro'),
  ('recomendacion', 'comida'),
  ('recomendacion', 'bodega'),
  ('recomendacion', 'salud'),
  ('recomendacion', 'clases'),
  ('recomendacion', 'mascotas'),
  ('recomendacion', 'otro'),
  ('favor_pide', 'herramientas'),
  ('favor_pide', 'materiales'),
  ('favor_pide', 'habilidades'),
  ('favor_pide', 'movilidad'),
  ('favor_pide', 'ayuda_temporal'),
  ('favor_pide', 'otro'),
  ('favor_ofrece', 'herramientas'),
  ('favor_ofrece', 'materiales'),
  ('favor_ofrece', 'habilidades'),
  ('favor_ofrece', 'movilidad'),
  ('favor_ofrece', 'ayuda_temporal'),
  ('favor_ofrece', 'otro'),
  ('emergencia_reporte', 'herido'),
  ('emergencia_reporte', 'atrapado'),
  ('emergencia_reporte', 'adulto_mayor'),
  ('emergencia_reporte', 'sin_agua'),
  ('emergencia_reporte', 'sin_alimentos'),
  ('emergencia_reporte', 'derrumbe'),
  ('emergencia_reporte', 'otro'),
  ('emergencia_recurso', 'agua'),
  ('emergencia_recurso', 'albergue'),
  ('emergencia_recurso', 'medicinas'),
  ('emergencia_recurso', 'alimentos'),
  ('emergencia_recurso', 'movilidad'),
  ('emergencia_recurso', 'herramientas'),
  ('emergencia_recurso', 'otro')
on conflict do nothing;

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
  v_uid      uuid := auth.uid();
  v_row      public.publicaciones;
  v_titulo   text := regexp_replace(trim(coalesce(p_titulo, '')), '\s+', ' ', 'g');
  v_desc     text := nullif(trim(coalesce(p_descripcion, '')), '');
  v_cat      text := coalesce(nullif(trim(p_categoria), ''), 'otro');
  v_contacto text := nullif(regexp_replace(coalesce(p_contacto, ''), '[[:space:]().-]', '', 'g'), '');
  v_precio   text := nullif(trim(coalesce(p_precio_ref, '')), '');
begin
  if v_uid is null then
    raise exception 'No autenticado' using errcode = '42501';
  end if;

  -- Validación del servidor (la app valida lo mismo, pero no se confía en
  -- ella). Códigos AY01x: error de negocio permanente; la cola lo muestra
  -- como «No se pudo enviar» con este mensaje.
  if not exists (select 1 from privado.categorias_publicacion c where c.tipo = p_tipo) then
    raise exception 'Tipo de publicación no válido' using errcode = 'AY014';
  end if;
  if not exists (select 1 from privado.categorias_publicacion c
                  where c.tipo = p_tipo and c.categoria = v_cat) then
    raise exception 'La categoría «%» no corresponde a este tipo de publicación', v_cat
      using errcode = 'AY010';
  end if;
  if char_length(v_titulo) not between 3 and 80 then
    raise exception 'Elige una plantilla o escribe un título de 3 a 80 letras'
      using errcode = 'AY011';
  end if;
  if v_contacto is not null and v_contacto !~ '^\+?[0-9]{7,15}$' then
    raise exception 'El teléfono debe tener entre 7 y 15 dígitos' using errcode = 'AY012';
  end if;
  if char_length(v_precio) > 40 then
    raise exception 'El precio admite hasta 40 caracteres' using errcode = 'AY013';
  end if;
  if char_length(v_desc) > 1000 then
    raise exception 'El detalle admite hasta 1000 caracteres' using errcode = 'AY015';
  end if;

  insert into public.publicaciones (
    client_id, autor_id, tipo, categoria, titulo, descripcion, precio_ref, contacto,
    ubicacion, radio_m, urgencia, emergencia_id, imagen_url)
  values (
    p_client_id, v_uid, p_tipo, v_cat, v_titulo, v_desc,
    v_precio, v_contacto, public.punto(p_lat, p_lng), coalesce(p_radio_m, 1000),
    p_urgencia, p_emergencia_id, p_imagen_url)
  on conflict (client_id) do update
    set titulo = excluded.titulo,
        descripcion = excluded.descripcion
    where public.publicaciones.autor_id = v_uid
  returning * into v_row;

  return v_row;
end $$;
