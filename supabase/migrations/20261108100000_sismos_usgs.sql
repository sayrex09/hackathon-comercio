-- Sismos reales (USGS + EMSC) → emergencias automáticas.
-- La ingesta corre en el servidor (scripts/sismos.mjs con la service_role key); los vecinos NO pueden
-- crear emergencias a mano ni con esta función. Defensa en profundidad: aunque el script falle sus
-- filtros, la función vuelve a exigir sismo confirmado, M >= 5 y coordenadas válidas.

alter table public.emergencias
  add column if not exists origen    text not null default 'manual' check (origen in ('manual', 'sismo_auto')),
  add column if not exists fuente_id text,
  add column if not exists magnitud  numeric(3, 1),
  add column if not exists fuentes   text[];

create unique index if not exists emergencias_fuente_id_uidx
  on public.emergencias (fuente_id) where fuente_id is not null;

create or replace function public.ingestar_sismo(
  p_fuente_id  text,
  p_mag        numeric,
  p_lat        double precision,
  p_lng        double precision,
  p_titulo     text,
  p_descripcion text,
  p_radio_m    integer,
  p_confirmado boolean,
  p_fuentes    text[]
) returns uuid
language plpgsql security definer set search_path = public, extensions as $$
declare
  v_id uuid;
  v_existente record;
begin
  if p_fuente_id is null or length(p_fuente_id) < 3 then
    raise exception 'fuente_id requerido' using errcode = '22023';
  end if;
  if not coalesce(p_confirmado, false) then
    raise exception 'sismo sin confirmar: no activa emergencia' using errcode = '22023';
  end if;
  if p_mag is null or p_mag < 5.0 or p_mag > 10 then
    raise exception 'magnitud fuera de rango' using errcode = '22023';
  end if;
  if p_lat is null or p_lng is null or p_lat not between -90 and 90 or p_lng not between -180 and 180 then
    raise exception 'coordenadas inválidas' using errcode = '22023';
  end if;
  p_radio_m := greatest(100, least(coalesce(p_radio_m, 40000), 100000));

  -- ¿ya existe esta emergencia? (idempotente: se actualiza el texto, NO se reabre si alguien la cerró)
  select id, activa into v_existente from public.emergencias where fuente_id = p_fuente_id;
  if found then
    update public.emergencias
       set titulo = left(p_titulo, 120), descripcion = left(p_descripcion, 600),
           magnitud = round(p_mag, 1), fuentes = p_fuentes
     where id = v_existente.id;
    return v_existente.id;
  end if;

  -- réplicas: si ya hay una emergencia de sismo activa que cubre este epicentro, no se crea otra
  select id into v_id
    from public.emergencias
   where activa and tipo = 'sismo'
     and ST_DWithin(centro, public.punto(p_lat, p_lng), radio_m)
   order by creado_en desc
   limit 1;
  if found then
    return v_id;
  end if;

  insert into public.emergencias (titulo, tipo, descripcion, centro, radio_m, activa, origen, fuente_id, magnitud, fuentes)
  values (left(p_titulo, 120), 'sismo', left(p_descripcion, 600), public.punto(p_lat, p_lng), p_radio_m,
          true, 'sismo_auto', p_fuente_id, round(p_mag, 1), p_fuentes)
  returning id into v_id;
  return v_id;
end $$;

-- Cierra emergencias automáticas: > 48 h, o retiradas por el catálogo (solo las de las últimas 6 h
-- que ya no figuran entre los sismos vigentes). También cierra su tablero, como cerrar_emergencia().
create or replace function public.cerrar_sismos_auto(p_vigentes text[], p_catalogo_ok boolean)
returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_ids uuid[];
begin
  select coalesce(array_agg(id), '{}') into v_ids
    from public.emergencias
   where activa and origen = 'sismo_auto'
     and (
       creado_en < now() - interval '48 hours'
       or (p_catalogo_ok and creado_en > now() - interval '6 hours' and not (fuente_id = any (coalesce(p_vigentes, '{}'))))
     );
  if array_length(v_ids, 1) is null then
    return 0;
  end if;
  update public.emergencias set activa = false, cerrado_en = now() where id = any (v_ids);
  update public.publicaciones set estado = 'cerrada'
   where emergencia_id = any (v_ids) and estado in ('activa', 'en_atencion');
  return array_length(v_ids, 1);
end $$;

revoke all on function public.ingestar_sismo(text, numeric, double precision, double precision, text, text, integer, boolean, text[]) from public, anon, authenticated;
revoke all on function public.cerrar_sismos_auto(text[], boolean) from public, anon, authenticated;
grant execute on function public.ingestar_sismo(text, numeric, double precision, double precision, text, text, integer, boolean, text[]) to service_role;
grant execute on function public.cerrar_sismos_auto(text[], boolean) to service_role;
