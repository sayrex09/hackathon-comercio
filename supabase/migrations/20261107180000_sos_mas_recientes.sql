-- Orden "recientes" para el tablero SOS: lo último que se reportó va primero.
-- Se cambia la firma (nuevo parámetro p_orden), por eso se reemplaza la función en vez de sobrecargarla
-- (una sobrecarga haría ambiguas las llamadas con parámetros con nombre de PostgREST).

drop function if exists public.publicaciones_cercanas(double precision, double precision, integer, text[], boolean, integer, uuid);

create or replace function public.publicaciones_cercanas(
  p_lat          double precision,
  p_lng          double precision,
  p_radio_m      integer default 1000,
  p_tipos        text[]  default null,
  p_solo_activas boolean default true,
  p_limite       integer default 100,
  p_id           uuid    default null,  -- si viene, devuelve solo esa publicación (detalle)
  p_orden        text    default 'relevancia'  -- 'recientes' = más nuevas primero (tablero SOS)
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
   order by (case when p_orden = 'recientes' then 0
                  when b.tipo like 'emergencia_%' then coalesce(b.urgencia, 1) else 0 end) desc,
            (case when p_orden = 'recientes' then b.creado_en end) desc nulls last,
            avales desc,
            b.distancia_m asc
   limit p_limite;
$$;

grant execute on function public.publicaciones_cercanas(double precision, double precision, integer, text[], boolean, integer, uuid, text) to anon, authenticated;
