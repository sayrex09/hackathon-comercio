-- =====================================================================
-- Ayni · Privacidad de ubicación/teléfono y mínimo privilegio
--
-- Corrige (verificado contra Supabase local el 2026-11-07):
--   S1 (crítico)  Cualquier usuario —incluso anónimo— podía hacer
--                 PATCH perfiles {rol:'moderador', verificado:true} y luego
--                 declarar emergencias. La política "editar el propio" no
--                 limita columnas.
--   S2 (alto)     La clave anon leía por REST la ubicación EXACTA de pedidos y
--                 reportes SOS (publicaciones.ubicacion), el contacto, la
--                 ubicación desde la que se avaló (avales.ubicacion_aval) y la
--                 última ubicación y teléfono de cada vecino (perfiles).
--   S3 (alto)     El "jitter" de publicaciones_cercanas dependía solo de
--                 md5(id) — id público —, así que cualquiera podía restarlo.
--                 distancia_m y el filtro por radio se calculaban sobre la
--                 ubicación exacta (trilateración).
--   S4 (medio)    Realtime emitía la fila completa (ubicación y contacto).
--
-- Comportamiento conservado: lista/mapa/detalle siguen usando la RPC
-- publicaciones_cercanas con la misma firma; usuarios no autorizados siguen
-- viendo una ubicación aproximada (ahora 50–150 m, determinística por
-- publicación con sal secreta). Autorizados = autor, moderador, quien ya
-- respondió "ofrezco ayuda"/"voy en camino", o tipos públicos por naturaleza.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Esquema privado (no expuesto por la API) con la sal del enmascarado
-- ---------------------------------------------------------------------
create schema if not exists privado;
revoke all on schema privado from public, anon, authenticated;

create table if not exists privado.ajustes (
  clave text primary key,
  valor bytea not null
);
revoke all on privado.ajustes from public, anon, authenticated;

insert into privado.ajustes (clave, valor)
values ('sal_ubicacion', extensions.gen_random_bytes(32))
on conflict (clave) do nothing;

-- Punto público: desplaza la ubicación 50–150 m en una dirección derivada de
-- HMAC(id, sal). Determinístico (no se puede promediar con consultas
-- repetidas) e irreversible sin la sal. Si faltara la sal devuelve NULL
-- (falla cerrada: no se muestra ubicación).
create or replace function privado.punto_publico(p_id uuid, p_ubicacion extensions.geography)
returns extensions.geography
language sql stable set search_path = '' as $$
  select extensions.ST_Project(
           p_ubicacion,
           (50 + (((get_byte(h.d, 2) << 8) | get_byte(h.d, 3)) % 101))::double precision,
           ((((get_byte(h.d, 0) << 8) | get_byte(h.d, 1))::double precision / 65536.0) * 2 * pi()))
    from (select extensions.hmac(convert_to(p_id::text, 'UTF8'),
                                 (select a.valor from privado.ajustes a where a.clave = 'sal_ubicacion'),
                                 'sha256') as d) h;
$$;
revoke all on function privado.punto_publico(uuid, extensions.geography) from public, anon, authenticated;

-- Tipos cuya ubicación y contacto son públicos por naturaleza
create or replace function privado.tipo_publico(p_tipo text)
returns boolean language sql immutable set search_path = '' as $$
  select p_tipo in ('servicio', 'recomendacion', 'favor_ofrece', 'emergencia_recurso');
$$;
revoke all on function privado.tipo_publico(text) from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- 2. Privilegios: mínimo necesario por tabla y por columna
--    (RLS sigue activo; esto limita QUÉ columnas se leen/escriben)
-- ---------------------------------------------------------------------
revoke all on all tables in schema public from anon, authenticated;

-- perfiles: sin telefono, ubicacion ni barrio en lectura pública.
-- Solo se editan campos de presentación; rol y verificado NO (S1).
grant select (id, nombre, avatar_url, rol, verificado, creado_en) on public.perfiles to anon, authenticated;
grant update (nombre, avatar_url, telefono, barrio) on public.perfiles to authenticated;

-- publicaciones: sin ubicacion ni contacto (se leen vía RPC).
-- Se crean solo vía publicar(); el autor/moderador solo cambia el estado.
grant select (id, client_id, autor_id, tipo, categoria, titulo, descripcion, precio_ref,
              radio_m, estado, urgencia, emergencia_id, imagen_url, creado_en, actualizado_en)
  on public.publicaciones to anon, authenticated;
grant update (estado) on public.publicaciones to authenticated;
grant delete on public.publicaciones to authenticated;

-- avales: sin ubicacion_aval. Se crean solo vía avalar().
grant select (id, publicacion_id, usuario_id, comentario, creado_en) on public.avales to anon, authenticated;
grant delete on public.avales to authenticated;

-- respuestas, emergencias, recursos: sin columnas sensibles; escritura según RLS
grant select on public.respuestas, public.emergencias, public.recursos_emergencia to anon, authenticated;
grant insert, delete on public.respuestas to authenticated;
grant insert, update on public.emergencias to authenticated;
grant insert, update, delete on public.recursos_emergencia to authenticated;

-- ---------------------------------------------------------------------
-- 3. Perfil propio (incluye teléfono): solo vía RPC
-- ---------------------------------------------------------------------
create or replace function public.mi_perfil()
returns table (id uuid, nombre text, avatar_url text, telefono text, rol text, verificado boolean)
language sql stable security definer set search_path = public as $$
  select p.id, p.nombre, p.avatar_url, p.telefono, p.rol, p.verificado
    from public.perfiles p
   where p.id = auth.uid();
$$;
revoke all on function public.mi_perfil() from public, anon;
grant execute on function public.mi_perfil() to authenticated;

-- ---------------------------------------------------------------------
-- 4. publicaciones_cercanas: misma firma; todo dato geométrico para no
--    autorizados sale del punto público (lat/lng, distancia y filtro radio).
--    security definer porque las columnas ubicacion/contacto ya no son
--    legibles por anon/authenticated. Las filas siguen siendo públicas (la
--    política de lectura es using (true)); la autorización por fila se
--    implementa aquí abajo.
-- ---------------------------------------------------------------------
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
   order by (case when f.tipo like 'emergencia_%' then coalesce(f.urgencia, 1) else 0 end) desc,
            avales desc,
            f.dist asc
   limit least(greatest(coalesce(p_limite, 100), 1), 200);
$$;

-- ---------------------------------------------------------------------
-- 5. publicar: security definer (fija autor_id = auth.uid() por sí misma);
--    ya no guarda la "última ubicación conocida" del vecino.
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- 6. avalar: la regla de < 3 km se mide contra el punto que el vecino puede
--    ver (evita trilaterar la ubicación exacta con el error AY004); ya no
--    guarda la última ubicación del vecino en su perfil.
-- ---------------------------------------------------------------------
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
  v_ref        extensions.geography;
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

  v_ref := case when privado.tipo_publico(v_pub.tipo) then v_pub.ubicacion
                else privado.punto_publico(v_pub.id, v_pub.ubicacion) end;
  if not ST_DWithin(v_ref, v_punto, 3000) then
    raise exception 'Solo vecinos de la zona (a menos de 3 km) pueden avalar' using errcode = 'AY004';
  end if;

  insert into public.avales (publicacion_id, usuario_id, comentario, ubicacion_aval)
  values (p_publicacion_id, v_uid, nullif(trim(coalesce(p_comentario, '')), ''), v_punto)
  on conflict (publicacion_id, usuario_id) do update set comentario = excluded.comentario;

  select count(*) into v_total from public.avales where publicacion_id = p_publicacion_id;
  return json_build_object('ok', true, 'avales', v_total);
end $$;
