-- =====================================================================
-- ROLLBACK de 20261107190000_privacidad_y_permisos.sql
-- Restaura funciones y permisos tal como estaban en 20261106200000_init.sql
-- (+ 20261107120000). NO es una migración: ejecutar a mano solo si hace falta
-- revertir, p. ej.:  psql "$DB_URL" -v ON_ERROR_STOP=1 -1 -f este_archivo.sql
-- Reabre las exposiciones S1–S4: usar solo como medida de emergencia.
-- =====================================================================

drop function if exists public.mi_perfil();

create or replace function public.publicaciones_cercanas(
  p_lat          double precision,
  p_lng          double precision,
  p_radio_m      integer default 1000,
  p_tipos        text[]  default null,
  p_solo_activas boolean default true,
  p_limite       integer default 100,
  p_id           uuid    default null   -- si viene, devuelve solo esa publicación (detalle)
)
returns table (
  id             uuid,
  client_id      uuid,
  autor_id       uuid,
  autor_nombre   text,
  autor_avatar   text,
  autor_verificado boolean,
  tipo           text,
  categoria      text,
  titulo         text,
  descripcion    text,
  precio_ref     text,
  contacto       text,
  lat            double precision,
  lng            double precision,
  radio_m        integer,
  estado         text,
  urgencia       smallint,
  emergencia_id  uuid,
  imagen_url     text,
  creado_en      timestamptz,
  distancia_m    integer,
  avales         integer,
  avalado_por_mi boolean,
  es_mia         boolean
)
language sql stable security invoker set search_path = public, extensions as $$
  with yo as (select auth.uid() as uid),
  base as (
    select p.*,
           pf.nombre      as autor_nombre,
           pf.avatar_url  as autor_avatar,
           pf.verificado  as autor_verificado,
           (p.autor_id = (select uid from yo)) as es_mia,
           -- ubicación exacta si es mía, pública por naturaleza, o ya respondí
           (p.autor_id = (select uid from yo)
             or p.tipo in ('servicio', 'recomendacion', 'favor_ofrece', 'emergencia_recurso')
             or exists (select 1 from public.respuestas r
                         where r.publicacion_id = p.id and r.usuario_id = (select uid from yo)
                           and r.tipo in ('ofrezco_ayuda', 'voy_en_camino'))) as exacta,
           ((('x' || substr(md5(p.id::text), 1, 8))::bit(32)::int % 180) - 90) * 0.000009 as jit_lat,
           ((('x' || substr(md5(p.id::text), 9, 8))::bit(32)::int % 180) - 90) * 0.000009 as jit_lng,
           ST_Distance(p.ubicacion, public.punto(p_lat, p_lng))::int as distancia_m
      from public.publicaciones p
      join public.perfiles pf on pf.id = p.autor_id
     where (p_id is not null and p.id = p_id)
        or (p_id is null
            and ST_DWithin(p.ubicacion, public.punto(p_lat, p_lng), p_radio_m)
            and (p_tipos is null or p.tipo = any (p_tipos))
            and (not p_solo_activas or p.estado in ('activa', 'en_atencion')))
  )
  select b.id, b.client_id, b.autor_id, b.autor_nombre, b.autor_avatar, b.autor_verificado,
         b.tipo, b.categoria, b.titulo, b.descripcion, b.precio_ref, b.contacto,
         ST_Y(b.ubicacion::geometry) + (case when b.exacta then 0 else b.jit_lat end) as lat,
         ST_X(b.ubicacion::geometry) + (case when b.exacta then 0 else b.jit_lng end) as lng,
         b.radio_m, b.estado, b.urgencia, b.emergencia_id, b.imagen_url, b.creado_en,
         b.distancia_m,
         (select count(*) from public.avales a where a.publicacion_id = b.id)::int as avales,
         exists (select 1 from public.avales a where a.publicacion_id = b.id and a.usuario_id = (select uid from yo)) as avalado_por_mi,
         b.es_mia
    from base b
   order by (case when b.tipo like 'emergencia_%' then coalesce(b.urgencia, 1) else 0 end) desc,
            avales desc,
            b.distancia_m asc
   limit p_limite;
$$;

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
language plpgsql security invoker set search_path = public, extensions as $$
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

  -- actualiza "última ubicación conocida" del vecino
  update public.perfiles set ubicacion = public.punto(p_lat, p_lng) where id = v_uid;

  return v_row;
end $$;

create or replace function public.avalar(
  p_publicacion_id uuid,
  p_lat            double precision,
  p_lng            double precision,
  p_comentario     text default null
)
returns json
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_uid        uuid := auth.uid();
  v_pub        public.publicaciones;
  v_punto      extensions.geography := public.punto(p_lat, p_lng);
  v_verificado boolean;
  v_total      int;
begin
  if v_uid is null then
    raise exception 'No autenticado' using errcode = '42501';
  end if;

  select verificado into v_verificado from public.perfiles where id = v_uid;
  if not coalesce(v_verificado, false) then
    raise exception 'Verifica tu cuenta para avalar a un vecino' using errcode = 'AY001';
  end if;

  select * into v_pub from public.publicaciones where id = p_publicacion_id;
  if not found then
    raise exception 'La publicación no existe' using errcode = 'AY002';
  end if;
  if v_pub.autor_id = v_uid then
    raise exception 'No puedes avalar tu propia publicación' using errcode = 'AY003';
  end if;
  if not ST_DWithin(v_pub.ubicacion, v_punto, 3000) then
    raise exception 'Solo vecinos de la zona (a menos de 3 km) pueden avalar' using errcode = 'AY004';
  end if;

  insert into public.avales (publicacion_id, usuario_id, comentario, ubicacion_aval)
  values (p_publicacion_id, v_uid, nullif(trim(coalesce(p_comentario, '')), ''), v_punto)
  on conflict (publicacion_id, usuario_id) do update set comentario = excluded.comentario;

  update public.perfiles set ubicacion = v_punto where id = v_uid;

  select count(*) into v_total from public.avales where publicacion_id = p_publicacion_id;
  return json_build_object('ok', true, 'avales', v_total);
end $$;

-- permisos originales
-- (Supabase concede ALL por default privileges; init.sql repetía select/insert/update/delete)
grant all on all tables in schema public to anon, authenticated;
grant execute on all functions in schema public to anon, authenticated;
revoke all on function public.cerrar_emergencia(uuid) from public, anon;
grant execute on function public.cerrar_emergencia(uuid) to authenticated;

drop schema if exists privado cascade;
delete from supabase_migrations.schema_migrations where version = '20261107190000';
