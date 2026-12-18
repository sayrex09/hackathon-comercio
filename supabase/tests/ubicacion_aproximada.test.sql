-- =====================================================================
-- Ayni · pgTAP: ubicación aproximada de servicios (RNF-10) y orden por
-- distancia (RF-05). Migración 20261108010000.
-- Ejecutar con supabase/tests/dry_run.sh (transacción + ROLLBACK, local).
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

-- Fixtures propias (UUID distintos a privacidad_permisos.test.sql):
-- A autora de servicios, B vecino, M moderador. Q = (-12.3000, -77.2000)
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
values
  ('00000000-0000-0000-0000-000000000000', 'aaaaaaaa-0000-4000-8000-000000000011', 'authenticated', 'authenticated', 'a2@test.local', '{"full_name":"Ana"}', false, now(), now()),
  ('00000000-0000-0000-0000-000000000000', 'bbbbbbbb-0000-4000-8000-000000000022', 'authenticated', 'authenticated', 'b2@test.local', '{"full_name":"Beto"}', false, now(), now()),
  ('00000000-0000-0000-0000-000000000000', 'dddddddd-0000-4000-8000-000000000044', 'authenticated', 'authenticated', 'm2@test.local', '{"full_name":"Mod"}', false, now(), now());
update public.perfiles set rol = 'moderador' where id = 'dddddddd-0000-4000-8000-000000000044';

set local role authenticated;
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-4000-8000-000000000011","role":"authenticated"}';
select lives_ok($$
  select public.publicar('22222222-0000-4000-8000-0000000000a1'::uuid, 'servicio', 'Gasfitería en casa de Ana',
                         -12.3000, -77.2000, 'gasfiteria', null, 's/ 50', '51933333333');
  -- ~300 m al norte, sin avales
  select public.publicar('22222222-0000-4000-8000-0000000000a2'::uuid, 'servicio', 'Costura cerca',
                         -12.2973, -77.2000, 'otro', null, null, '51933333333');
  -- ~800 m al sur, con avales
  select public.publicar('22222222-0000-4000-8000-0000000000a3'::uuid, 'servicio', 'Electricista lejos pero avalado',
                         -12.3072, -77.2000, 'otro', null, null, '51933333333');
  select public.publicar('22222222-0000-4000-8000-0000000000a4'::uuid, 'emergencia_recurso', 'Punto de agua',
                         -12.3000, -77.2000, 'otro', null, null, null);
$$, 'A publica 3 servicios y un recurso de emergencia');

reset role;
insert into public.avales (publicacion_id, usuario_id)
select p.id, u.id
  from public.publicaciones p
 cross join (values ('bbbbbbbb-0000-4000-8000-000000000022'::uuid),
                    ('dddddddd-0000-4000-8000-000000000044'::uuid)) u(id)
 where p.client_id = '22222222-0000-4000-8000-0000000000a3';

-- ---------------------------------------------------------------------
-- 1. RNF-10: tercero ve el servicio APROXIMADO pero conserva el contacto
-- ---------------------------------------------------------------------
set local role authenticated;
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-4000-8000-000000000022","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.3000, -77.2000)) between 49.5 and 150.5
          and c.contacto = '51933333333'
          and c.distancia_m between 49 and 151
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, null, true, 100,
          (select id from public.publicaciones where client_id = '22222222-0000-4000-8000-0000000000a1')) c),
  'B: servicio ajeno con ubicación aproximada (50–150 m) y contacto visible (RF-06)');

select is(
  (select count(*)::int
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, array['servicio']) c
    -- (authenticated no puede leer publicaciones.ubicacion: se compara con
    --  los puntos exactos conocidos de las fixtures)
    where exists (select 1 from (values (-12.3000, -77.2000), (-12.2973, -77.2000),
                                        (-12.3072, -77.2000)) e(lat, lng)
                   where extensions.ST_Distance(public.punto(c.lat, c.lng),
                                                public.punto(e.lat, e.lng)) < 0.5)),
  0, 'B: ningún servicio ajeno sale con coordenadas exactas en la lista');

select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.3000, -77.2000)) < 0.5
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, null, true, 100,
          (select id from public.publicaciones where client_id = '22222222-0000-4000-8000-0000000000a4')) c),
  'B: recurso de emergencia (punto de agua) se mantiene exacto');

-- ---------------------------------------------------------------------
-- 2. RF-05: orden por distancia (franjas de 100 m), luego avales
-- ---------------------------------------------------------------------
select is(
  (select array_agg(p.client_id::text order by c.ordinality)
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, array['servicio']) with ordinality c
     join public.publicaciones p on p.id = c.id
    where p.client_id::text like '22222222-%'),
  array['22222222-0000-4000-8000-0000000000a1',
        '22222222-0000-4000-8000-0000000000a2',
        '22222222-0000-4000-8000-0000000000a3'],
  'servicios: el más cercano primero aunque el lejano tenga más avales');

-- ---------------------------------------------------------------------
-- 3. Quien tiene relación directa sigue viendo exacto
-- ---------------------------------------------------------------------
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-4000-8000-000000000011","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.3000, -77.2000)) < 0.5 and c.es_mia
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, null, true, 100,
          (select id from public.publicaciones where client_id = '22222222-0000-4000-8000-0000000000a1')) c),
  'autora: ve su servicio exacto');

set local request.jwt.claims = '{"sub":"dddddddd-0000-4000-8000-000000000044","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.3000, -77.2000)) < 0.5
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, null, true, 100,
          (select id from public.publicaciones where client_id = '22222222-0000-4000-8000-0000000000a1')) c),
  'moderador: ve el servicio exacto');

set local role anon;
set local request.jwt.claims = '{"role":"anon"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.3000, -77.2000)) between 49.5 and 150.5
     from public.publicaciones_cercanas(-12.3000, -77.2000, 2000, null, true, 100,
          (select id from public.publicaciones where client_id = '22222222-0000-4000-8000-0000000000a1')) c),
  'anon: servicio aproximado');

select * from finish();
rollback;
