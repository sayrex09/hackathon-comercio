-- =====================================================================
-- Ayni · pgTAP: responder que se ayuda exige cuenta verificada (BUG-01).
-- Migración 20261108050000. Ejecutar con
-- supabase/tests/validar_migraciones_limpias.sh.
-- Actores: A (autor), C (anónima), V (verificada), M (moderadora).
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', u.id::uuid, 'authenticated', 'authenticated',
       u.correo, '{}'::jsonb, u.anonima, now(), now()
  from (values
    ('41000000-0000-4000-8000-00000000000a', 'autor@test.local', false),
    ('41000000-0000-4000-8000-00000000000c', null, true),
    ('41000000-0000-4000-8000-00000000000d', 'vecina@test.local', false),
    ('41000000-0000-4000-8000-00000000000e', 'mod@test.local', false)
  ) as u(id, correo, anonima);

update public.perfiles set rol = 'moderador' where id = '41000000-0000-4000-8000-00000000000e';

insert into public.publicaciones (id, client_id, autor_id, tipo, categoria, titulo, ubicacion, estado, contacto)
select p.id::uuid, gen_random_uuid(), '41000000-0000-4000-8000-00000000000a', 'emergencia_reporte', 'otro', 'Pedido de prueba',
       public.punto(-12.2000, -77.1000), 'activa', '51911111111'
  from (values ('42000000-0000-4000-8000-000000000001'), ('42000000-0000-4000-8000-000000000002')) as p(id);

-- Respuesta anterior a la migración: una carga sin auth.uid() no se rechaza.
select lives_ok($$ insert into public.respuestas (publicacion_id, usuario_id, tipo) values ('42000000-0000-4000-8000-000000000001', '41000000-0000-4000-8000-00000000000c', 'voy_en_camino') $$,
  'sin auth.uid() (servidor o seed) no se rechaza');

set local role authenticated;
set local request.jwt.claims = '{"sub":"41000000-0000-4000-8000-00000000000c","role":"authenticated"}';

select throws_ok($$ insert into public.respuestas (publicacion_id, usuario_id, tipo) values ('42000000-0000-4000-8000-000000000002', '41000000-0000-4000-8000-00000000000c', 'voy_en_camino') $$,
  'AY020', null, 'anónima: no puede decir que va en camino');
select throws_ok($$ insert into public.respuestas (publicacion_id, usuario_id, tipo) values ('42000000-0000-4000-8000-000000000002', '41000000-0000-4000-8000-00000000000c', 'ofrezco_ayuda') $$,
  'AY020', null, 'anónima: no puede ofrecer ayuda');
select lives_ok($$ insert into public.respuestas (publicacion_id, usuario_id, tipo) values ('42000000-0000-4000-8000-000000000002', '41000000-0000-4000-8000-00000000000c', 'comentario') $$,
  'anónima: puede comentar');
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) >= 1 and c.contacto is null
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, false, 100, '42000000-0000-4000-8000-000000000001'::uuid) c),
  'anónima con una respuesta antigua: sin ubicación exacta ni contacto');

set local request.jwt.claims = '{"sub":"41000000-0000-4000-8000-00000000000d","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) >= 1 and c.contacto is null
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, false, 100, '42000000-0000-4000-8000-000000000002'::uuid) c),
  'verificada antes de responder: sin ubicación exacta ni contacto');
select lives_ok($$ insert into public.respuestas (publicacion_id, usuario_id, tipo) values ('42000000-0000-4000-8000-000000000002', '41000000-0000-4000-8000-00000000000d', 'voy_en_camino') $$,
  'verificada: puede decir que va en camino');
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) < 0.5 and c.contacto = '51911111111'
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, false, 100, '42000000-0000-4000-8000-000000000002'::uuid) c),
  'verificada tras responder: ubicación exacta y contacto');

set local request.jwt.claims = '{"sub":"41000000-0000-4000-8000-00000000000e","role":"authenticated"}';
select lives_ok($$ insert into public.respuestas (publicacion_id, usuario_id, tipo) values ('42000000-0000-4000-8000-000000000002', '41000000-0000-4000-8000-00000000000e', 'ofrezco_ayuda') $$,
  'moderadora: puede ofrecer ayuda');

-- Al verificarse, la respuesta antigua vuelve a autorizar: no se borró nada.
reset role;
update public.perfiles set verificado = true where id = '41000000-0000-4000-8000-00000000000c';
set local role authenticated;
set local request.jwt.claims = '{"sub":"41000000-0000-4000-8000-00000000000c","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) < 0.5 and c.contacto = '51911111111'
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, false, 100, '42000000-0000-4000-8000-000000000001'::uuid) c),
  'al verificarse recupera el acceso de su respuesta antigua');

select * from finish();
rollback;
