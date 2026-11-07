-- Reconcilia dos cambios de publicaciones_cercanas:
--  · 20261107180000_sos_mas_recientes: añade p_orden ('recientes' = lo último primero en el tablero SOS)
--  · 20261107190000_privacidad_y_permisos: la recrea con privacidad (security definer, punto público) pero con la firma
--    ANTIGUA de 7 parámetros, lo que deja dos sobrecargas y hace ambiguas las llamadas de PostgREST sin p_orden.
-- Aquí se elimina la sobrecarga de 7 parámetros y se deja UNA función: la versión con privacidad + p_orden.

drop function if exists public.publicaciones_cercanas(double precision, double precision, integer, text[], boolean, integer, uuid);
drop function if exists public.publicaciones_cercanas(double precision, double precision, integer, text[], boolean, integer, uuid, text);

create or replace function public.publicaciones_cercanas(
  p_lat          double precision,
  p_lng          double precision,
  p_radio_m      integer default 1000,
  p_tipos        text[]  default null,
  p_solo_activas boolean default true,
  p_limite       integer default 100,
  p_id           uuid    default null,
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
language sql stable security definer set search_path = public, extensions as $$
  with yo as (
    select auth.uid() as uid, public.es_moderador() as moderador
  ),
  centro as (
    select public.punto(p_lat, p_lng) as g,
           least(greatest(coalesce(p_radio_m, 1000), 0), 20000) as radio
  ),
  cand as (
    select p.*,
           pf.nombre     as autor_nombre,
           pf.avatar_url as autor_avatar,
           pf.verificado as autor_verificado,
           (p.autor_id = yo.uid) as es_mia,
           coalesce(
             p.autor_id = yo.uid
             or yo.moderador
             or privado.tipo_publico(p.tipo)
             or exists (select 1 from public.respuestas r
                         where r.publicacion_id = p.id and r.usuario_id = yo.uid
                           and r.tipo in ('ofrezco_ayuda', 'voy_en_camino')),
             false) as autorizado
      from public.publicaciones p
      join public.perfiles pf on pf.id = p.autor_id
      cross join yo
      cross join centro
     where (p_id is not null and p.id = p_id)
        or (p_id is null
            -- prefiltro por índice con margen > desplazamiento máximo (150 m)
            and ST_DWithin(p.ubicacion, centro.g, centro.radio + 200)
            and (p_tipos is null or p.tipo = any (p_tipos))
            and (not p_solo_activas or p.estado in ('activa', 'en_atencion')))
  ),
  vis as (
    select c.*,
           case when c.autorizado then c.ubicacion
                else privado.punto_publico(c.id, c.ubicacion) end as ubic_visible
      from cand c
  ),
  fin as (
    select v.*, ST_Distance(v.ubic_visible, centro.g)::int as dist
      from vis v cross join centro
     where p_id is not null or ST_DWithin(v.ubic_visible, centro.g, centro.radio)
  )
  select f.id, f.client_id, f.autor_id, f.autor_nombre, f.autor_avatar, f.autor_verificado,
         f.tipo, f.categoria, f.titulo, f.descripcion, f.precio_ref,
         case when f.autorizado then f.contacto else null end as contacto,
         ST_Y(f.ubic_visible::geometry) as lat,
         ST_X(f.ubic_visible::geometry) as lng,
         f.radio_m, f.estado, f.urgencia, f.emergencia_id, f.imagen_url, f.creado_en,
         f.dist as distancia_m,
         (select count(*) from public.avales a where a.publicacion_id = f.id)::int as avales,
         exists (select 1 from public.avales a
                  where a.publicacion_id = f.id and a.usuario_id = (select uid from yo)) as avalado_por_mi,
         f.es_mia
    from fin f
   order by (case when p_orden = 'recientes' then 0
                  when f.tipo like 'emergencia_%' then coalesce(f.urgencia, 1) else 0 end) desc,
            (case when p_orden = 'recientes' then f.creado_en end) desc nulls last,
            avales desc,
            f.dist asc
   limit least(greatest(coalesce(p_limite, 100), 1), 200);
$$;

grant execute on function public.publicaciones_cercanas(double precision, double precision, integer, text[], boolean, integer, uuid, text) to anon, authenticated;
