-- =====================================================================
-- Ayni · pgTAP: resumen de emergencia. Migración 20261108040000.
-- Ejecutar con supabase/tests/validar_migraciones_limpias.sh.
-- Actores: M (moderador), A (autor de los SOS), V1 y V2 (voluntarios).
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', u.id::uuid, 'authenticated', 'authenticated',
       u.correo, jsonb_build_object('full_name', u.nombre), false, now(), now()
  from (values
    ('10000000-0000-4000-8000-00000000000a', 'mod@test.local', 'Mod'),
    ('10000000-0000-4000-8000-00000000000b', 'autor@test.local', 'Autor'),
    ('10000000-0000-4000-8000-00000000000c', 'v1@test.local', 'Vol Uno'),
    ('10000000-0000-4000-8000-00000000000d', 'v2@test.local', 'Vol Dos')
  ) as u(id, correo, nombre);

update public.perfiles set rol = 'moderador' where id = '10000000-0000-4000-8000-00000000000a';

insert into public.emergencias (id, titulo, tipo, centro, radio_m) values
  ('20000000-0000-4000-8000-000000000001', 'Sismo', 'sismo', public.punto(-12.4, -77.3), 3000),
  ('20000000-0000-4000-8000-000000000002', 'Otra', 'incendio', public.punto(-12.5, -77.3), 3000);

-- S1 sin ayuda · S2 solo con respuesta de su autor · S3 ofrecen ayuda ·
-- S4 voy en camino · S5 cerrado · R1 recurso · X1 de otra emergencia.
insert into public.publicaciones (id, client_id, autor_id, tipo, categoria, titulo, ubicacion, estado, emergencia_id)
select p.id::uuid, gen_random_uuid(), '10000000-0000-4000-8000-00000000000b', p.tipo, 'otro', 'Reporte de prueba',
       public.punto(-12.4, -77.3), p.estado, p.em::uuid
  from (values
    ('30000000-0000-4000-8000-000000000001', 'emergencia_reporte', 'activa', '20000000-0000-4000-8000-000000000001'),
    ('30000000-0000-4000-8000-000000000002', 'emergencia_reporte', 'activa', '20000000-0000-4000-8000-000000000001'),
    ('30000000-0000-4000-8000-000000000003', 'emergencia_reporte', 'activa', '20000000-0000-4000-8000-000000000001'),
    ('30000000-0000-4000-8000-000000000004', 'emergencia_reporte', 'activa', '20000000-0000-4000-8000-000000000001'),
    ('30000000-0000-4000-8000-000000000005', 'emergencia_reporte', 'cerrada', '20000000-0000-4000-8000-000000000001'),
    ('30000000-0000-4000-8000-000000000006', 'emergencia_recurso', 'activa', '20000000-0000-4000-8000-000000000001'),
    ('30000000-0000-4000-8000-000000000007', 'emergencia_reporte', 'activa', '20000000-0000-4000-8000-000000000002')
  ) as p(id, tipo, estado, em);

insert into public.respuestas (publicacion_id, usuario_id, tipo) values
  ('30000000-0000-4000-8000-000000000002', '10000000-0000-4000-8000-00000000000b', 'voy_en_camino'),
  ('30000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-00000000000c', 'ofrezco_ayuda'),
  ('30000000-0000-4000-8000-000000000003', '10000000-0000-4000-8000-00000000000d', 'comentario'),
  ('30000000-0000-4000-8000-000000000004', '10000000-0000-4000-8000-00000000000c', 'voy_en_camino'),
  ('30000000-0000-4000-8000-000000000005', '10000000-0000-4000-8000-00000000000d', 'voy_en_camino'),
  ('30000000-0000-4000-8000-000000000007', '10000000-0000-4000-8000-00000000000a', 'voy_en_camino');

set local role authenticated;
set local request.jwt.claims = '{"sub":"10000000-0000-4000-8000-00000000000a","role":"authenticated"}';

select is(
  (select r.sos_activos from public.resumen_emergencia('20000000-0000-4000-8000-000000000001') r),
  4, 'cuenta solo los SOS abiertos de esta emergencia, sin recursos');
select is(
  (select r.sin_respuesta from public.resumen_emergencia('20000000-0000-4000-8000-000000000001') r),
  2, 'sin respuesta: ni los comentarios ni el propio autor cuentan como ayuda');
select is(
  (select r.en_camino from public.resumen_emergencia('20000000-0000-4000-8000-000000000001') r),
  1, 'en camino: solo los SOS abiertos con voy_en_camino de otra persona');
select is(
  (select r.voluntarios from public.resumen_emergencia('20000000-0000-4000-8000-000000000001') r),
  2, 'voluntarios: personas distintas, sin el autor, también en SOS ya cerrados');
select is(
  (select r.sos_activos from public.resumen_emergencia('20000000-0000-4000-8000-000000000002') r),
  1, 'no mezcla emergencias');
select is(
  (select r.sos_activos from public.resumen_emergencia('20000000-0000-4000-8000-0000000000ff') r),
  0, 'una emergencia que no existe da ceros');

set local request.jwt.claims = '{"sub":"10000000-0000-4000-8000-00000000000c","role":"authenticated"}';
select throws_ok(
  $$select * from public.resumen_emergencia('20000000-0000-4000-8000-000000000001')$$,
  '42501', null, 'un vecino no puede ver el resumen');

set local role anon;
set local request.jwt.claims = '{"role":"anon"}';
select throws_ok(
  $$select * from public.resumen_emergencia('20000000-0000-4000-8000-000000000001')$$,
  '42501', null, 'el rol anon no tiene permiso de ejecución');

select * from finish();
rollback;
