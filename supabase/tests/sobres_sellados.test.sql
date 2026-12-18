-- =====================================================================
-- Ayni · pgTAP: buzón de sobres sellados (mensajes sin internet).
-- Migración 20261110120000. Ejecutar con
-- supabase/tests/validar_migraciones_limpias.sh.
-- Actores: U (cuenta verificada), N (sesión anónima), L (límite por hora).
-- Etiquetas: 1111… general · aaaa…/bbbb…/cccc… recoger y borrar ·
-- dddd… límite · eeee… lote de 50 · ffff… tope de 100 al recoger.
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
select '00000000-0000-0000-0000-000000000000', u.id::uuid, 'authenticated', 'authenticated',
       u.correo, '{}'::jsonb, u.anonima, now(), now()
  from (values
    ('52000000-0000-4000-8000-00000000000a', 'u@test.local', false),
    ('52000000-0000-4000-8000-00000000000b', null, true),
    ('52000000-0000-4000-8000-00000000000c', 'l@test.local', false)
  ) as u(id, correo, anonima);

-- ---------------------------------------------------------------------
-- 1. Nadie toca la tabla directo; las funciones exigen sesión
-- ---------------------------------------------------------------------
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';
select throws_ok('select * from public.sobres_sellados', '42501', null, 'anon: no lee la tabla');
select throws_ok($$ insert into public.sobres_sellados (id, para, sobre, expira_en, subido_por)
  values (gen_random_uuid(), '1111111111111111', 'x', now() + interval '1 hour', gen_random_uuid()) $$,
  '42501', null, 'anon: no escribe en la tabla');
select throws_ok($$ select public.dejar_sobres('[]'::jsonb) $$,
  '42501', null, 'anon: no puede ejecutar dejar_sobres');
select throws_ok($$ select * from public.recoger_sobres(array['1111111111111111']) $$,
  '42501', null, 'anon: no puede ejecutar recoger_sobres');
select throws_ok($$ select public.borrar_sobres(array[gen_random_uuid()], array['1111111111111111']) $$,
  '42501', null, 'anon: no puede ejecutar borrar_sobres');

set local role authenticated;
set local request.jwt.claims = '{"sub":"52000000-0000-4000-8000-00000000000a","role":"authenticated"}';
select throws_ok('select * from public.sobres_sellados', '42501', null, 'authenticated: no lee la tabla');
select throws_ok($$ insert into public.sobres_sellados (id, para, sobre, expira_en, subido_por)
  values (gen_random_uuid(), '1111111111111111', 'x', now() + interval '1 hour', '52000000-0000-4000-8000-00000000000a') $$,
  '42501', null, 'authenticated: no escribe en la tabla');
select throws_ok('delete from public.sobres_sellados', '42501', null, 'authenticated: no borra en la tabla');

-- Rol authenticated pero sin usuario en el JWT: no hay sesión.
set local request.jwt.claims = '{"role":"authenticated"}';
select throws_ok($$ select public.dejar_sobres('[]'::jsonb) $$,
  '42501', 'No autenticado', 'sin sesión: dejar_sobres falla');
select throws_ok($$ select * from public.recoger_sobres(array['1111111111111111']) $$,
  '42501', 'No autenticado', 'sin sesión: recoger_sobres falla');
select throws_ok($$ select public.borrar_sobres(array[gen_random_uuid()], array['1111111111111111']) $$,
  '42501', 'No autenticado', 'sin sesión: borrar_sobres falla');

-- ---------------------------------------------------------------------
-- 2. dejar_sobres: validación del lote (U)
-- ---------------------------------------------------------------------
set local request.jwt.claims = '{"sub":"52000000-0000-4000-8000-00000000000a","role":"authenticated"}';

select is(public.dejar_sobres('[]'::jsonb), 0, 'lista vacía: no guarda nada');
select throws_ok($$ select public.dejar_sobres('{"id":"x"}'::jsonb) $$,
  'AY030', null, 'el lote debe ser una lista: AY030');
select throws_ok($$ select public.dejar_sobres(null) $$,
  'AY030', null, 'lote nulo: AY030');
select throws_ok($$
  select public.dejar_sobres((select jsonb_agg(jsonb_build_object(
           'id', gen_random_uuid(), 'para', 'eeeeeeeeeeeeeeee', 'sobre', 'x',
           'expira_en', extract(epoch from now() + interval '1 hour') * 1000))
         from generate_series(1, 51)))
$$, 'AY030', null, 'más de 50 sobres: AY030');
select is(
  public.dejar_sobres((select jsonb_agg(jsonb_build_object(
           'id', gen_random_uuid(), 'para', 'eeeeeeeeeeeeeeee', 'sobre', 'x',
           'expira_en', extract(epoch from now() + interval '1 hour') * 1000))
         from generate_series(1, 50))),
  50, 'exactamente 50 sobres: se guardan');

select throws_ok($$ select public.dejar_sobres('["hola"]'::jsonb) $$,
  'AY031', null, 'un sobre que no es objeto: AY031');
select throws_ok($$ select public.dejar_sobres(
  '[{"id":"no-es-uuid","para":"1111111111111111","sobre":"x","expira_en":99999999999999}]'::jsonb) $$,
  'AY031', null, 'id que no es uuid: AY031');
select throws_ok($$ select public.dejar_sobres(
  '[{"para":"1111111111111111","sobre":"x","expira_en":99999999999999}]'::jsonb) $$,
  'AY031', null, 'sobre sin id: AY031');
select throws_ok($$ select public.dejar_sobres(
  '[{"id":"53000000-0000-4000-8000-0000000000f1","para":"1111111111111111","sobre":"x","expira_en":"mañana"}]'::jsonb) $$,
  'AY031', null, 'caducidad que no es número: AY031');
select throws_ok($$ select public.dejar_sobres(
  '[{"id":"53000000-0000-4000-8000-0000000000f1","para":"ABCDEF0123456789","sobre":"x","expira_en":99999999999999}]'::jsonb) $$,
  'AY032', null, 'etiqueta en mayúsculas: AY032');
select throws_ok($$ select public.dejar_sobres(
  '[{"id":"53000000-0000-4000-8000-0000000000f1","para":"111111111111111","sobre":"x","expira_en":99999999999999}]'::jsonb) $$,
  'AY032', null, 'etiqueta de 15 caracteres: AY032');
select throws_ok($$ select public.dejar_sobres(
  '[{"id":"53000000-0000-4000-8000-0000000000f1","para":"1111111111111111","sobre":"","expira_en":99999999999999}]'::jsonb) $$,
  'AY033', null, 'sobre vacío: AY033');
select throws_ok($$ select public.dejar_sobres(
  '[{"id":"53000000-0000-4000-8000-0000000000f1","para":"1111111111111111","sobre":{"a":1},"expira_en":99999999999999}]'::jsonb) $$,
  'AY033', null, 'sobre que no es texto: AY033');
select throws_ok($$
  select public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-0000000000f1', 'para', '1111111111111111', 'sobre', repeat('x', 4097),
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000)))
$$, 'AY033', null, 'sobre de más de 4096 caracteres: AY033');
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000001', 'para', '1111111111111111', 'sobre', repeat('x', 4096),
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'sobre de 4096 caracteres: se guarda');

-- Un sobre inválido tumba todo el lote, aunque los demás estén bien.
select throws_ok($$
  select public.dejar_sobres(jsonb_build_array(
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000002', 'para', '1111111111111111',
                       'sobre', 'bueno', 'expira_en', extract(epoch from now() + interval '1 hour') * 1000),
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000003', 'para', 'xyz',
                       'sobre', 'malo', 'expira_en', extract(epoch from now() + interval '1 hour') * 1000)))
$$, 'AY032', null, 'lote con un sobre inválido: AY032');

-- ---------------------------------------------------------------------
-- 3. Caducidad: recorte a 24 h, caducados ignorados
-- ---------------------------------------------------------------------
select is(
  public.dejar_sobres(jsonb_build_array(
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000010', 'para', '1111111111111111',
                       'sobre', 'lejano', 'expira_en', extract(epoch from now() + interval '48 hours') * 1000),
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000011', 'para', '1111111111111111',
                       'sobre', 'pronto', 'expira_en', extract(epoch from now() + interval '2 hours') * 1000),
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000012', 'para', '1111111111111111',
                       'sobre', 'caducado', 'expira_en', extract(epoch from now() - interval '1 minute') * 1000))),
  2, 'un sobre ya caducado se ignora sin error');
select is(
  public.dejar_sobres('[
    {"id":"53000000-0000-4000-8000-000000000014","para":"1111111111111111","sobre":"enorme","expira_en":1e30},
    {"id":"53000000-0000-4000-8000-000000000015","para":"1111111111111111","sobre":"negativo","expira_en":-1e30}
  ]'::jsonb),
  1, 'caducidades fuera de rango: la enorme se recorta, la negativa se ignora');
select is(
  public.dejar_sobres('[{"id":"53000000-0000-4000-8000-000000000013","para":"1111111111111111","sobre":"x","expira_en":0}]'::jsonb),
  0, 'un lote solo de caducados devuelve 0');

reset role;
select is((select count(*)::int from public.sobres_sellados
            where id in ('53000000-0000-4000-8000-000000000002', '53000000-0000-4000-8000-000000000003')),
  0, 'del lote inválido no se guardó ninguno');
select is((select expira_en from public.sobres_sellados where id = '53000000-0000-4000-8000-000000000010'),
  now() + interval '24 hours', 'caducidad de 48 h: se recorta a 24 h');
select is((select expira_en from public.sobres_sellados where id = '53000000-0000-4000-8000-000000000014'),
  now() + interval '24 hours', 'caducidad enorme: se recorta a 24 h');
select ok((select abs(extract(epoch from expira_en - (now() + interval '2 hours'))) < 0.001
             from public.sobres_sellados where id = '53000000-0000-4000-8000-000000000011'),
  'caducidad de 2 h: se respeta (precisión de milisegundos)');
select is((select count(*)::int from public.sobres_sellados
            where id in ('53000000-0000-4000-8000-000000000012', '53000000-0000-4000-8000-000000000013',
                         '53000000-0000-4000-8000-000000000015')),
  0, 'los caducados no se guardaron');
select is((select subido_por from public.sobres_sellados where id = '53000000-0000-4000-8000-000000000010'),
  '52000000-0000-4000-8000-00000000000a'::uuid, 'subido_por es quien llamó');

-- ---------------------------------------------------------------------
-- 4. Idempotencia
-- ---------------------------------------------------------------------
set local role authenticated;
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000020', 'para', '1111111111111111', 'sobre', 'hola',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'primera vez: se guarda');
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000020', 'para', '1111111111111111', 'sobre', 'hola',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  0, 'reenviar el mismo sobre devuelve 0');
select is(
  public.dejar_sobres(jsonb_build_array(
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000021', 'para', '1111111111111111',
                       'sobre', 'doble', 'expira_en', extract(epoch from now() + interval '1 hour') * 1000),
    jsonb_build_object('id', '53000000-0000-4000-8000-000000000021', 'para', '1111111111111111',
                       'sobre', 'doble', 'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'el mismo id dos veces en un lote: se guarda una vez');

-- Otro celular (sesión anónima) sube el mismo sobre que ya llegó.
set local request.jwt.claims = '{"sub":"52000000-0000-4000-8000-00000000000b","role":"authenticated"}';
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000020', 'para', '1111111111111111', 'sobre', 'hola',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  0, 'otro celular reenvía el mismo sobre: devuelve 0');
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000022', 'para', '1111111111111111', 'sobre', 'anónimo',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'una sesión anónima puede dejar sobres');

reset role;
select is((select count(*)::int from public.sobres_sellados
            where id in ('53000000-0000-4000-8000-000000000020', '53000000-0000-4000-8000-000000000021')),
  2, 'cada id quedó una sola vez');
select is((select subido_por from public.sobres_sellados where id = '53000000-0000-4000-8000-000000000020'),
  '52000000-0000-4000-8000-00000000000a'::uuid, 'el reenvío no cambia la fila original');

-- ---------------------------------------------------------------------
-- 5. Limpieza: dejar_sobres borra los caducados de toda la tabla
-- ---------------------------------------------------------------------
insert into public.sobres_sellados (id, para, sobre, expira_en, creado_en, subido_por) values
  ('53000000-0000-4000-8000-000000000030', 'bbbbbbbbbbbbbbbb', 'viejo',
   now() - interval '1 second', now() - interval '1 day', '52000000-0000-4000-8000-00000000000a');

set local role authenticated;
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000031', 'para', '1111111111111111', 'sobre', 'nuevo',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'dejar un sobre nuevo');
reset role;
select is((select count(*)::int from public.sobres_sellados where id = '53000000-0000-4000-8000-000000000030'),
  0, 'el sobre caducado de otra etiqueta se borró');

-- ---------------------------------------------------------------------
-- 6. recoger_sobres (N recoge lo que subió U)
-- ---------------------------------------------------------------------
insert into public.sobres_sellados (id, para, sobre, expira_en, creado_en, subido_por) values
  ('53000000-0000-4000-8000-000000000040', 'aaaaaaaaaaaaaaaa', 'para A',
   now() + interval '1 hour', now() - interval '1 minute', '52000000-0000-4000-8000-00000000000a'),
  ('53000000-0000-4000-8000-000000000041', 'bbbbbbbbbbbbbbbb', 'para B',
   now() + interval '1 hour', now() - interval '5 minutes', '52000000-0000-4000-8000-00000000000a'),
  ('53000000-0000-4000-8000-000000000042', 'cccccccccccccccc', 'para C',
   now() + interval '1 hour', now() - interval '3 minutes', '52000000-0000-4000-8000-00000000000a'),
  ('53000000-0000-4000-8000-000000000043', 'aaaaaaaaaaaaaaaa', 'para A, caducado',
   now() - interval '1 second', now() - interval '2 minutes', '52000000-0000-4000-8000-00000000000a');
insert into public.sobres_sellados (id, para, sobre, expira_en, subido_por)
select gen_random_uuid(), 'ffffffffffffffff', 'x', now() + interval '1 hour', '52000000-0000-4000-8000-00000000000a'
  from generate_series(1, 120);

set local role authenticated;
select is(
  array(select r.id from public.recoger_sobres(array['aaaaaaaaaaaaaaaa', 'bbbbbbbbbbbbbbbb']) r),
  '{53000000-0000-4000-8000-000000000041,53000000-0000-4000-8000-000000000040}'::uuid[],
  'recoger: solo las etiquetas pedidas, sin caducados, del más antiguo al más nuevo');
select is((select r.sobre from public.recoger_sobres(array['cccccccccccccccc']) r),
  'para C', 'recoger devuelve el texto del sobre');
select is((select r.expira_en from public.recoger_sobres(array['cccccccccccccccc']) r),
  now() + interval '1 hour', 'recoger devuelve la caducidad');
select is((select count(*)::int from public.recoger_sobres(array['ffffffffffffffff'])),
  100, 'recoger devuelve como mucho 100');
select is((select count(*)::int from public.recoger_sobres(array['9999999999999999'])),
  0, 'una etiqueta sin sobres: no devuelve nada');
select throws_ok($$ select * from public.recoger_sobres(array[]::text[]) $$,
  'AY030', null, 'recoger sin etiquetas: AY030');
select throws_ok($$ select * from public.recoger_sobres(null) $$,
  'AY030', null, 'recoger con etiquetas nulas: AY030');
select throws_ok($$ select * from public.recoger_sobres(array['aaaaaaaaaaaaaaaa', 'bbbbbbbbbbbbbbbb',
    'cccccccccccccccc', 'dddddddddddddddd', 'eeeeeeeeeeeeeeee']) $$,
  'AY030', null, 'recoger con 5 etiquetas: AY030');
select throws_ok($$ select * from public.recoger_sobres(array['zzzzzzzzzzzzzzzz']) $$,
  'AY032', null, 'recoger con una etiqueta inválida: AY032');
select throws_ok($$ select * from public.recoger_sobres(array['aaaaaaaaaaaaaaaa', null]) $$,
  'AY032', null, 'recoger con una etiqueta nula: AY032');

-- ---------------------------------------------------------------------
-- 7. borrar_sobres: hace falta el id Y la etiqueta
-- ---------------------------------------------------------------------
select is(
  public.borrar_sobres('{53000000-0000-4000-8000-000000000040,53000000-0000-4000-8000-000000000041}'::uuid[],
                       array['cccccccccccccccc']),
  0, 'borrar con otra etiqueta: no borra nada');
select is(
  public.borrar_sobres('{53000000-0000-4000-8000-000000000040,53000000-0000-4000-8000-000000000041}'::uuid[],
                       array['aaaaaaaaaaaaaaaa']),
  1, 'borrar: solo la fila cuyo id y etiqueta coinciden');
select is(
  array(select r.id from public.recoger_sobres(array['aaaaaaaaaaaaaaaa', 'bbbbbbbbbbbbbbbb']) r),
  '{53000000-0000-4000-8000-000000000041}'::uuid[],
  'el sobre de la otra etiqueta sigue ahí');
select is(
  public.borrar_sobres('{53000000-0000-4000-8000-000000000041}'::uuid[],
                       array['aaaaaaaaaaaaaaaa', 'bbbbbbbbbbbbbbbb']),
  1, 'borrar con la etiqueta correcta');
select is(
  public.borrar_sobres('{53000000-0000-4000-8000-000000000041}'::uuid[], array['bbbbbbbbbbbbbbbb']),
  0, 'borrar dos veces: la segunda devuelve 0');
select throws_ok($$ select public.borrar_sobres(
    (select array_agg(gen_random_uuid()) from generate_series(1, 101)), array['aaaaaaaaaaaaaaaa']) $$,
  'AY030', null, 'borrar más de 100 ids: AY030');
select throws_ok($$ select public.borrar_sobres(array[gen_random_uuid()], array['aaaaaaaaaaaaaaaa',
    'bbbbbbbbbbbbbbbb', 'cccccccccccccccc', 'dddddddddddddddd', 'eeeeeeeeeeeeeeee']) $$,
  'AY030', null, 'borrar con 5 etiquetas: AY030');
select throws_ok($$ select public.borrar_sobres(array[gen_random_uuid()], array['AAAAAAAAAAAAAAAA']) $$,
  'AY032', null, 'borrar con una etiqueta inválida: AY032');

-- ---------------------------------------------------------------------
-- 8. Límite por hora: L ya subió 300 sobres en la última hora (y 400 antes)
-- ---------------------------------------------------------------------
reset role;
insert into public.sobres_sellados (id, para, sobre, expira_en, creado_en, subido_por)
select gen_random_uuid(), 'dddddddddddddddd', 'x', now() + interval '1 hour',
       case when g <= 300 then now() - interval '30 minutes' else now() - interval '2 hours' end,
       '52000000-0000-4000-8000-00000000000c'
  from generate_series(1, 700) g;

set local role authenticated;
set local request.jwt.claims = '{"sub":"52000000-0000-4000-8000-00000000000c","role":"authenticated"}';
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000050', 'para', 'dddddddddddddddd', 'sobre', 'x',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'con 300 en la última hora todavía puede subir (lo de hace más de 1 h no cuenta)');
select throws_ok($$
  select public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000051', 'para', 'dddddddddddddddd', 'sobre', 'x',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000)))
$$, 'AY034', null, 'con más de 300 en la última hora: AY034');

set local request.jwt.claims = '{"sub":"52000000-0000-4000-8000-00000000000a","role":"authenticated"}';
select is(
  public.dejar_sobres(jsonb_build_array(jsonb_build_object(
    'id', '53000000-0000-4000-8000-000000000052', 'para', 'dddddddddddddddd', 'sobre', 'x',
    'expira_en', extract(epoch from now() + interval '1 hour') * 1000))),
  1, 'el límite es por usuario: U sí puede subir');

select * from finish();
rollback;
