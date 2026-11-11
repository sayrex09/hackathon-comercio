-- =====================================================================
-- Ayni · Mensajes sin internet: buzón de sobres sellados.
--
-- Los mensajes privados van cifrados de punta a punta y saltan de celular
-- en celular. Cuando un celular recupera internet sube los «sobres
-- sellados» que lleva; el destinatario los recoge cuando él tiene internet.
--
-- El servidor no puede leer un sobre. Solo guarda su id, la etiqueta del
-- destinatario (`para`: 16 hex seudónimos derivados de su llave pública,
-- ver ayni_app/lib/features/mensajes/domain/cripto_mensajes.dart), el texto
-- opaco y la caducidad. Cada sobre vive como máximo 24 h.
--
-- Nadie lee ni escribe la tabla directo (RLS sin políticas y sin
-- privilegios para anon/authenticated). Solo estas funciones, que exigen
-- sesión (también anónima):
--   dejar_sobres(jsonb)            sube hasta 50 sobres; idempotente por id
--   recoger_sobres(text[])         hasta 100 sobres vigentes de 1–4 etiquetas
--   borrar_sobres(uuid[], text[])  borra los ya recogidos (id Y etiqueta)
--
-- Errores:
--   42501 sin sesión ('No autenticado', como el resto de funciones)
--   AY030 tamaño de lote inválido: no es una lista, más de 50 sobres, 0 o
--         más de 4 etiquetas al recoger, más de 4 etiquetas o más de 100
--         ids al borrar
--   AY031 sobre mal formado: no es un objeto, `id` no es un uuid o
--         `expira_en` no es un número (epoch en milisegundos)
--   AY032 etiqueta inválida (no son 16 caracteres hex en minúscula)
--   AY033 el sobre no es texto, está vacío o pasa de 4096 caracteres
--   AY034 más de 300 sobres subidos en la última hora (anti abuso). A
--         diferencia de los demás, es temporal: se puede reintentar luego.
--
-- Rollback: supabase/rollback/20261110120000_sobres_sellados.down.sql
-- Prueba:   supabase/tests/sobres_sellados.test.sql
-- =====================================================================

create table public.sobres_sellados (
  id          uuid primary key,
  para        text not null check (para ~ '^[0-9a-f]{16}$'),
  sobre       text not null check (char_length(sobre) between 1 and 4096),
  expira_en   timestamptz not null,
  creado_en   timestamptz not null default now(),
  subido_por  uuid not null default auth.uid()
);
-- recoger_sobres: por etiqueta y vigencia.
create index sobres_sellados_para_expira_idx on public.sobres_sellados (para, expira_en);
-- Límite por hora de dejar_sobres.
create index sobres_sellados_subido_idx on public.sobres_sellados (subido_por, creado_en);
-- Limpieza de caducados en cada dejar_sobres.
create index sobres_sellados_expira_idx on public.sobres_sellados (expira_en);

-- Sin políticas: con RLS activo nadie ve filas por la API. Además se quitan
-- los privilegios que Supabase da por defecto a las tablas nuevas.
alter table public.sobres_sellados enable row level security;
revoke all on public.sobres_sellados from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- dejar_sobres: p_sobres = [{"id": "<uuid>", "para": "<16 hex>",
--   "sobre": "<texto>", "expira_en": <epoch en ms>}, ...] (hasta 50).
-- Si un sobre es inválido no se guarda ninguno. La caducidad se recorta a
-- 24 h desde ahora; los sobres ya caducados se ignoran (no es error).
-- Reenviar un sobre que ya está (mismo id) no lo duplica ni lo cambia.
-- Devuelve cuántos sobres nuevos se guardaron.
-- ---------------------------------------------------------------------
create or replace function public.dejar_sobres(p_sobres jsonb)
returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_uid        uuid := auth.uid();
  v_ahora_ms   numeric := extract(epoch from now()) * 1000;
  v_tope       timestamptz := now() + interval '24 hours';
  v_tope_ms    numeric := extract(epoch from now() + interval '24 hours') * 1000;
  v_ids        uuid[] := '{}';
  v_paras      text[] := '{}';
  v_sobres     text[] := '{}';
  v_expiras    timestamptz[] := '{}';
  v_elem       jsonb;
  v_pos        bigint;
  v_ms         numeric;
  v_recientes  integer;
  v_insertados integer;
begin
  if v_uid is null then
    raise exception 'No autenticado' using errcode = '42501';
  end if;

  if p_sobres is null or jsonb_typeof(p_sobres) <> 'array' then
    raise exception 'Los sobres deben llegar en una lista' using errcode = 'AY030';
  end if;
  if jsonb_array_length(p_sobres) > 50 then
    raise exception 'Se pueden subir hasta 50 sobres a la vez' using errcode = 'AY030';
  end if;

  -- Primero se valida todo el lote: si un sobre es inválido, no se guarda
  -- ninguno.
  for v_elem, v_pos in
    select x.elem, x.pos
      from jsonb_array_elements(p_sobres) with ordinality as x(elem, pos)
     order by x.pos
  loop
    if jsonb_typeof(v_elem) <> 'object' then
      raise exception 'El sobre % no es un objeto', v_pos using errcode = 'AY031';
    end if;
    if jsonb_typeof(v_elem -> 'id') is distinct from 'string'
       or (v_elem ->> 'id') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then
      raise exception 'El sobre % no tiene un id válido', v_pos using errcode = 'AY031';
    end if;
    if jsonb_typeof(v_elem -> 'para') is distinct from 'string'
       or (v_elem ->> 'para') !~ '^[0-9a-f]{16}$' then
      raise exception 'El sobre % tiene una etiqueta inválida', v_pos using errcode = 'AY032';
    end if;
    if jsonb_typeof(v_elem -> 'sobre') is distinct from 'string'
       or char_length(v_elem ->> 'sobre') not between 1 and 4096 then
      raise exception 'El sobre % debe ser un texto de 1 a 4096 caracteres', v_pos
        using errcode = 'AY033';
    end if;
    if jsonb_typeof(v_elem -> 'expira_en') is distinct from 'number' then
      raise exception 'El sobre % no tiene una caducidad válida', v_pos using errcode = 'AY031';
    end if;

    -- Se compara en milisegundos antes de convertir: un número enorme o
    -- negativo no llega a to_timestamp (fuera de rango).
    v_ms := (v_elem -> 'expira_en')::numeric;
    continue when v_ms <= v_ahora_ms;  -- ya caducó: se ignora

    v_ids     := array_append(v_ids, (v_elem ->> 'id')::uuid);
    v_paras   := array_append(v_paras, v_elem ->> 'para');
    v_sobres  := array_append(v_sobres, v_elem ->> 'sobre');
    v_expiras := array_append(v_expiras,
                   case when v_ms >= v_tope_ms then v_tope
                        else to_timestamp((v_ms / 1000)::double precision) end);
  end loop;

  if cardinality(v_ids) = 0 then
    return 0;
  end if;

  -- Anti abuso: lo que esta sesión subió en la última hora. Se cuenta antes
  -- de la limpieza, así los caducados recientes también cuentan.
  select count(*) into v_recientes
    from (select 1
            from public.sobres_sellados s
           where s.subido_por = v_uid
             and s.creado_en > now() - interval '1 hour'
           limit 301) x;
  if v_recientes > 300 then
    raise exception 'Demasiados sobres subidos en la última hora. Intenta de nuevo más tarde.'
      using errcode = 'AY034';
  end if;

  -- Limpieza: borra los caducados de toda la tabla. Salta las filas que otra
  -- llamada esté borrando en ese momento, para no esperar entre celulares.
  delete from public.sobres_sellados s
   where s.id in (select c.id
                    from public.sobres_sellados c
                   where c.expira_en <= now()
                     for update skip locked);

  insert into public.sobres_sellados (id, para, sobre, expira_en, subido_por)
  select n.id, n.para, n.sobre, n.expira_en, v_uid
    from unnest(v_ids, v_paras, v_sobres, v_expiras) as n(id, para, sobre, expira_en)
  on conflict (id) do nothing;
  get diagnostics v_insertados = row_count;

  return v_insertados;
end $$;

-- ---------------------------------------------------------------------
-- recoger_sobres: sobres vigentes de 1 a 4 etiquetas, del más antiguo al
-- más nuevo, como mucho 100. No los borra: el cliente llama a
-- borrar_sobres cuando ya los guardó.
-- ---------------------------------------------------------------------
create or replace function public.recoger_sobres(p_para text[])
returns table (id uuid, sobre text, expira_en timestamptz)
language plpgsql stable security definer set search_path = public as $$
#variable_conflict use_column
begin
  if auth.uid() is null then
    raise exception 'No autenticado' using errcode = '42501';
  end if;
  if coalesce(cardinality(p_para), 0) not between 1 and 4 then
    raise exception 'Se pueden pedir sobres de 1 a 4 etiquetas a la vez' using errcode = 'AY030';
  end if;
  if exists (select 1 from unnest(p_para) as e(etiqueta)
              where e.etiqueta is null or e.etiqueta !~ '^[0-9a-f]{16}$') then
    raise exception 'Etiqueta inválida' using errcode = 'AY032';
  end if;

  return query
  select s.id, s.sobre, s.expira_en
    from public.sobres_sellados s
   where s.para = any (p_para)
     and s.expira_en > now()
   order by s.creado_en, s.id
   limit 100;
end $$;

-- ---------------------------------------------------------------------
-- borrar_sobres: borra solo las filas cuyo id está en p_ids Y cuya etiqueta
-- está en p_para; sin conocer la etiqueta nadie borra sobres ajenos.
-- Devuelve cuántas borró.
-- ---------------------------------------------------------------------
create or replace function public.borrar_sobres(p_ids uuid[], p_para text[])
returns integer
language plpgsql security definer set search_path = public as $$
declare
  v_borrados integer;
begin
  if auth.uid() is null then
    raise exception 'No autenticado' using errcode = '42501';
  end if;
  if coalesce(cardinality(p_ids), 0) > 100 then
    raise exception 'Se pueden borrar hasta 100 sobres a la vez' using errcode = 'AY030';
  end if;
  if coalesce(cardinality(p_para), 0) > 4 then
    raise exception 'Se pueden usar hasta 4 etiquetas a la vez' using errcode = 'AY030';
  end if;
  if exists (select 1 from unnest(p_para) as e(etiqueta)
              where e.etiqueta is null or e.etiqueta !~ '^[0-9a-f]{16}$') then
    raise exception 'Etiqueta inválida' using errcode = 'AY032';
  end if;

  delete from public.sobres_sellados s
   where s.id = any (p_ids)
     and s.para = any (p_para);
  get diagnostics v_borrados = row_count;

  return v_borrados;
end $$;

revoke all on function public.dejar_sobres(jsonb) from public, anon;
revoke all on function public.recoger_sobres(text[]) from public, anon;
revoke all on function public.borrar_sobres(uuid[], text[]) from public, anon;
grant execute on function public.dejar_sobres(jsonb) to authenticated;
grant execute on function public.recoger_sobres(text[]) to authenticated;
grant execute on function public.borrar_sobres(uuid[], text[]) to authenticated;
