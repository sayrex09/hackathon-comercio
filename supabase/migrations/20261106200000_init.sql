-- =====================================================================
-- Ayni · esquema inicial
-- Una sola entidad "publicaciones" con tipo; emergencia = filtro + tema.
-- =====================================================================

create extension if not exists postgis with schema extensions;
create extension if not exists pgcrypto with schema extensions;

-- ---------------------------------------------------------------------
-- Perfiles (1:1 con auth.users)
-- ---------------------------------------------------------------------
create table public.perfiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  nombre      text not null default 'Vecino',
  avatar_url  text,
  telefono    text,
  ubicacion   extensions.geography(Point, 4326),
  barrio      text,
  rol         text not null default 'vecino' check (rol in ('vecino', 'moderador')),
  verificado  boolean not null default false,
  creado_en   timestamptz not null default now()
);
create index perfiles_ubicacion_gix on public.perfiles using gist (ubicacion);

-- Crea el perfil al registrarse (anónimo o con proveedor)
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfiles (id, nombre, avatar_url, verificado)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', 'Vecino'),
    new.raw_user_meta_data ->> 'avatar_url',
    coalesce(new.is_anonymous, false) = false
  )
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Cuando un anónimo vincula Google / correo pasa a "verificado"
create or replace function public.handle_user_updated()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  update public.perfiles
     set verificado = (coalesce(new.is_anonymous, false) = false),
         nombre     = case
                        when nombre = 'Vecino' then coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name', nombre)
                        else nombre
                      end,
         avatar_url = coalesce(avatar_url, new.raw_user_meta_data ->> 'avatar_url')
   where id = new.id;
  return new;
end $$;

create trigger on_auth_user_updated
  after update of is_anonymous, raw_user_meta_data, email on auth.users
  for each row execute function public.handle_user_updated();

-- ---------------------------------------------------------------------
-- Emergencias (declaradas por un moderador; activan el Modo Emergencia)
-- ---------------------------------------------------------------------
create table public.emergencias (
  id          uuid primary key default gen_random_uuid(),
  titulo      text not null,
  tipo        text not null check (tipo in ('sismo', 'inundacion', 'incendio', 'huaico', 'otro')),
  descripcion text,
  centro      extensions.geography(Point, 4326) not null,
  radio_m     integer not null default 3000 check (radio_m between 100 and 100000),
  activa      boolean not null default true,
  creado_por  uuid references public.perfiles (id) on delete set null,
  creado_en   timestamptz not null default now(),
  cerrado_en  timestamptz
);
create index emergencias_centro_gix on public.emergencias using gist (centro);
create index emergencias_activa_idx on public.emergencias (activa);

-- ---------------------------------------------------------------------
-- Publicaciones (servicios, recomendaciones, favores, reportes, recursos)
-- ---------------------------------------------------------------------
create table public.publicaciones (
  id             uuid primary key default gen_random_uuid(),
  client_id      uuid not null unique,                       -- idempotencia de la cola offline
  autor_id       uuid not null references public.perfiles (id) on delete cascade,
  tipo           text not null check (tipo in (
                   'servicio', 'recomendacion', 'favor_pide', 'favor_ofrece',
                   'emergencia_reporte', 'emergencia_recurso')),
  categoria      text not null default 'otro',
  titulo         text not null check (char_length(titulo) between 3 and 80),
  descripcion    text check (char_length(descripcion) <= 1000),
  precio_ref     text,
  contacto       text,
  ubicacion      extensions.geography(Point, 4326) not null,
  radio_m        integer not null default 1000,
  estado         text not null default 'activa' check (estado in ('activa', 'en_atencion', 'resuelta', 'cerrada')),
  urgencia       smallint check (urgencia between 1 and 3),
  emergencia_id  uuid references public.emergencias (id) on delete set null,
  imagen_url     text,
  creado_en      timestamptz not null default now(),
  actualizado_en timestamptz not null default now()
);
create index publicaciones_ubicacion_gix on public.publicaciones using gist (ubicacion);
create index publicaciones_tipo_estado_idx on public.publicaciones (tipo, estado);
create index publicaciones_creado_idx on public.publicaciones (creado_en desc);
create index publicaciones_emergencia_idx on public.publicaciones (emergencia_id) where emergencia_id is not null;

create or replace function public.set_actualizado_en()
returns trigger language plpgsql as $$
begin
  new.actualizado_en = now();
  return new;
end $$;

create trigger publicaciones_actualizado
  before update on public.publicaciones
  for each row execute function public.set_actualizado_en();

-- ---------------------------------------------------------------------
-- Avales ("Visto Bueno Vecinal"): uno por vecino, geo-verificado por RPC
-- ---------------------------------------------------------------------
create table public.avales (
  id             uuid primary key default gen_random_uuid(),
  publicacion_id uuid not null references public.publicaciones (id) on delete cascade,
  usuario_id     uuid not null references public.perfiles (id) on delete cascade,
  comentario     text check (char_length(comentario) <= 280),
  ubicacion_aval extensions.geography(Point, 4326),
  creado_en      timestamptz not null default now(),
  unique (publicacion_id, usuario_id)
);
create index avales_publicacion_idx on public.avales (publicacion_id);

-- ---------------------------------------------------------------------
-- Respuestas (comentarios, "puedo ayudar", "voy en camino")
-- ---------------------------------------------------------------------
create table public.respuestas (
  id             uuid primary key default gen_random_uuid(),
  publicacion_id uuid not null references public.publicaciones (id) on delete cascade,
  usuario_id     uuid not null references public.perfiles (id) on delete cascade,
  tipo           text not null default 'comentario' check (tipo in ('comentario', 'ofrezco_ayuda', 'voy_en_camino')),
  texto          text check (char_length(texto) <= 500),
  creado_en      timestamptz not null default now()
);
create index respuestas_publicacion_idx on public.respuestas (publicacion_id);

-- "Voy en camino" pasa el reporte a "en atención"
create or replace function public.marcar_en_atencion()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.tipo in ('voy_en_camino', 'ofrezco_ayuda') then
    update public.publicaciones
       set estado = 'en_atencion'
     where id = new.publicacion_id and estado = 'activa';
  end if;
  return new;
end $$;

create trigger respuestas_en_atencion
  after insert on public.respuestas
  for each row execute function public.marcar_en_atencion();

-- ---------------------------------------------------------------------
-- Recursos de emergencia (directorio precargado offline)
-- ---------------------------------------------------------------------
create table public.recursos_emergencia (
  id         uuid primary key default gen_random_uuid(),
  nombre     text not null,
  tipo       text not null check (tipo in (
               'bomberos', 'samu', 'policia', 'indeci', 'serenazgo', 'hospital',
               'albergue', 'punto_encuentro', 'grupo_apoyo')),
  telefono   text,
  direccion  text,
  ubicacion  extensions.geography(Point, 4326),
  zona       text,
  orden      integer not null default 100
);
create index recursos_emergencia_ubicacion_gix on public.recursos_emergencia using gist (ubicacion);

-- ---------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------
create or replace function public.es_moderador()
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select rol = 'moderador' from public.perfiles where id = auth.uid()), false);
$$;

create or replace function public.punto(p_lat double precision, p_lng double precision)
returns extensions.geography language sql immutable as $$
  select extensions.ST_SetSRID(extensions.ST_MakePoint(p_lng, p_lat), 4326)::extensions.geography;
$$;

-- ---------------------------------------------------------------------
-- RPC: publicaciones_cercanas
-- Devuelve lat/lng (con jitter ~100 m para pedidos/reportes ajenos),
-- distancia, # avales y si el usuario actual ya avaló.
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- RPC: publicar (upsert idempotente por client_id → sync offline sin duplicados)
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

-- ---------------------------------------------------------------------
-- RPC: avalar (Visto Bueno Vecinal geo-verificado: < 3 km, cuenta verificada)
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

-- ---------------------------------------------------------------------
-- RPC: emergencia_activa_en (¿hay una emergencia declarada que me cubre?)
-- ---------------------------------------------------------------------
create or replace function public.emergencia_activa_en(p_lat double precision, p_lng double precision)
returns table (
  id uuid, titulo text, tipo text, descripcion text,
  lat double precision, lng double precision, radio_m integer, creado_en timestamptz,
  distancia_m integer
)
language sql stable security invoker set search_path = public, extensions as $$
  select e.id, e.titulo, e.tipo, e.descripcion,
         ST_Y(e.centro::geometry), ST_X(e.centro::geometry), e.radio_m, e.creado_en,
         ST_Distance(e.centro, public.punto(p_lat, p_lng))::int
    from public.emergencias e
   where e.activa
     and ST_DWithin(e.centro, public.punto(p_lat, p_lng), e.radio_m)
   order by e.creado_en desc
   limit 1;
$$;

-- ---------------------------------------------------------------------
-- RPC: recursos_cercanos (directorio de emergencia, ordenado por distancia)
-- ---------------------------------------------------------------------
create or replace function public.recursos_cercanos(p_lat double precision, p_lng double precision, p_radio_m integer default 10000)
returns table (
  id uuid, nombre text, tipo text, telefono text, direccion text, zona text,
  lat double precision, lng double precision, distancia_m integer, orden integer
)
language sql stable security invoker set search_path = public, extensions as $$
  select r.id, r.nombre, r.tipo, r.telefono, r.direccion, r.zona,
         ST_Y(r.ubicacion::geometry), ST_X(r.ubicacion::geometry),
         case when r.ubicacion is null then null else ST_Distance(r.ubicacion, public.punto(p_lat, p_lng))::int end,
         r.orden
    from public.recursos_emergencia r
   where r.ubicacion is null or ST_DWithin(r.ubicacion, public.punto(p_lat, p_lng), p_radio_m)
   order by r.orden asc, 9 asc nulls last;
$$;

-- ---------------------------------------------------------------------
-- RPC: declarar_emergencia / cerrar_emergencia (solo moderador)
-- ---------------------------------------------------------------------
create or replace function public.declarar_emergencia(
  p_titulo text, p_tipo text, p_lat double precision, p_lng double precision,
  p_radio_m integer default 3000, p_descripcion text default null
)
returns public.emergencias
language plpgsql security invoker set search_path = public, extensions as $$
declare v_row public.emergencias;
begin
  if not public.es_moderador() then
    raise exception 'Solo un moderador puede declarar una emergencia' using errcode = '42501';
  end if;
  insert into public.emergencias (titulo, tipo, descripcion, centro, radio_m, creado_por)
  values (p_titulo, p_tipo, p_descripcion, public.punto(p_lat, p_lng), p_radio_m, auth.uid())
  returning * into v_row;
  return v_row;
end $$;

create or replace function public.cerrar_emergencia(p_id uuid)
returns void
language plpgsql security invoker set search_path = public as $$
begin
  if not public.es_moderador() then
    raise exception 'Solo un moderador puede cerrar una emergencia' using errcode = '42501';
  end if;
  update public.emergencias set activa = false, cerrado_en = now() where id = p_id;
end $$;

-- ---------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------
alter table public.perfiles             enable row level security;
alter table public.emergencias          enable row level security;
alter table public.publicaciones        enable row level security;
alter table public.avales               enable row level security;
alter table public.respuestas           enable row level security;
alter table public.recursos_emergencia  enable row level security;

-- perfiles
create policy "perfiles: lectura pública"      on public.perfiles for select using (true);
create policy "perfiles: editar el propio"     on public.perfiles for update using (auth.uid() = id) with check (auth.uid() = id);

-- emergencias
create policy "emergencias: lectura pública"   on public.emergencias for select using (true);
create policy "emergencias: moderador escribe" on public.emergencias for insert with check (public.es_moderador());
create policy "emergencias: moderador edita"   on public.emergencias for update using (public.es_moderador());

-- publicaciones
create policy "publicaciones: lectura pública" on public.publicaciones for select using (true);
create policy "publicaciones: crear propias"   on public.publicaciones for insert with check (auth.uid() = autor_id);
create policy "publicaciones: editar propias"  on public.publicaciones for update
  using (auth.uid() = autor_id or public.es_moderador())
  with check (auth.uid() = autor_id or public.es_moderador());
create policy "publicaciones: borrar propias"  on public.publicaciones for delete using (auth.uid() = autor_id or public.es_moderador());

-- avales: solo lectura directa; se crean vía RPC avalar() (security definer)
create policy "avales: lectura pública"        on public.avales for select using (true);
create policy "avales: borrar el propio"       on public.avales for delete using (auth.uid() = usuario_id);

-- respuestas
create policy "respuestas: lectura pública"    on public.respuestas for select using (true);
create policy "respuestas: crear propias"      on public.respuestas for insert with check (auth.uid() = usuario_id);
create policy "respuestas: borrar propias"     on public.respuestas for delete using (auth.uid() = usuario_id);

-- recursos
create policy "recursos: lectura pública"      on public.recursos_emergencia for select using (true);
create policy "recursos: moderador escribe"    on public.recursos_emergencia for all using (public.es_moderador()) with check (public.es_moderador());

-- ---------------------------------------------------------------------
-- Realtime (tablero de emergencia en vivo)
-- ---------------------------------------------------------------------
alter publication supabase_realtime add table public.publicaciones;
alter publication supabase_realtime add table public.respuestas;
alter publication supabase_realtime add table public.emergencias;

-- ---------------------------------------------------------------------
-- Permisos
-- ---------------------------------------------------------------------
grant usage on schema public to anon, authenticated;
grant select on all tables in schema public to anon, authenticated;
grant insert, update, delete on public.publicaciones, public.respuestas, public.perfiles, public.emergencias, public.recursos_emergencia, public.avales to authenticated;
grant execute on all functions in schema public to anon, authenticated;
