-- =====================================================================
-- Ayni 2.0 · ubicación aproximada de servicios y orden por distancia
--
-- RNF-10 (Excel VecinoRed): «Ubicación exacta solo durante SOS/emergencia;
-- el resto del tiempo aproximada ('a 80 m')». Hasta ahora `tipo_publico`
-- (servicio, recomendacion, favor_ofrece, emergencia_recurso) entregaba la
-- ubicación EXACTA a cualquiera, y un servicio suele publicarse desde casa.
--
-- Cambios (solo `publicaciones_cercanas`, misma firma y permisos):
--   1. Se separa «ver contacto» (`autorizado`, sin cambios: RF-06 exige
--      poder llamar al prestador) de «ver ubicación exacta» (`exacta`).
--   2. Exacta solo para: autor, moderador, quien respondió «ofrezco ayuda»
--      o «voy en camino», y recursos de emergencia. El resto recibe el
--      punto público (HMAC, 50–150 m), también en lat/lng y distancia_m.
--   3. RF-05: orden por distancia en franjas de 100 m; dentro de la franja,
--      más avales. Emergencias siguen primero por urgencia.
--
-- Rollback: supabase/rollback/20261108010000_ubicacion_aproximada_y_orden_distancia.down.sql
-- Prueba:   supabase/tests/dry_run.sh  (transacción con ROLLBACK, solo local)
-- =====================================================================

create or replace function public.publicaciones_cercanas(
  p_lat          double precision,
  p_lng          double precision,
  p_radio_m      integer default 1000,
  p_tipos        text[]  default null,
  p_solo_activas boolean default true,
  p_limite       integer default 100,
  p_id           uuid    default null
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
             false) as autorizado,
           -- RNF-10: la ubicación EXACTA solo en emergencia o con relación
           -- directa (autor, moderador, quien se comprometió a ayudar) y
           -- para recursos de emergencia (punto de agua, olla común).
           -- Servicios, recomendaciones y favores: contacto público, pero
           -- ubicación aproximada (punto público 50–150 m).
           coalesce(
             p.autor_id = yo.uid
             or yo.moderador
             or p.tipo = 'emergencia_recurso'
             or exists (select 1 from public.respuestas r
                         where r.publicacion_id = p.id and r.usuario_id = yo.uid
                           and r.tipo in ('ofrezco_ayuda', 'voy_en_camino')),
             false) as exacta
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
           case when c.exacta then c.ubicacion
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
   -- RF-05: por distancia. En franjas de 100 m (el punto público ya mueve
   -- 50–150 m: afinar más sería ruido) y, dentro de la franja, más avales.
   order by (case when f.tipo like 'emergencia_%' then coalesce(f.urgencia, 1) else 0 end) desc,
            f.dist / 100 asc,
            avales desc,
            f.dist asc
   limit least(greatest(coalesce(p_limite, 100), 1), 200);
$$;
