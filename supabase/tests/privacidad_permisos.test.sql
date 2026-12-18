-- =====================================================================
-- Ayni · pruebas de privacidad y permisos (pgTAP)
-- Ejecutar:  npx supabase test db      (solo contra Supabase LOCAL)
-- Todo corre en una transacción con ROLLBACK: no deja datos.
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

-- ---------------------------------------------------------------------
-- Fixtures: A (autor verificado), B (vecino verificado),
--           C (anónimo sin verificar), M (moderador)
-- ---------------------------------------------------------------------
insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
values
  ('00000000-0000-0000-0000-000000000000', 'aaaaaaaa-0000-4000-8000-000000000001', 'authenticated', 'authenticated', 'a@test.local', '{"full_name":"Ana"}', false, now(), now()),
  ('00000000-0000-0000-0000-000000000000', 'bbbbbbbb-0000-4000-8000-000000000002', 'authenticated', 'authenticated', 'b@test.local', '{"full_name":"Beto"}', false, now(), now()),
  ('00000000-0000-0000-0000-000000000000', 'cccccccc-0000-4000-8000-000000000003', 'authenticated', 'authenticated', null, '{}', true, now(), now()),
  ('00000000-0000-0000-0000-000000000000', 'dddddddd-0000-4000-8000-000000000004', 'authenticated', 'authenticated', 'm@test.local', '{"full_name":"Mod"}', false, now(), now());
update public.perfiles set telefono = '51911111111' where id = 'aaaaaaaa-0000-4000-8000-000000000001';
update public.perfiles set telefono = '51922222222' where id = 'bbbbbbbb-0000-4000-8000-000000000002';
update public.perfiles set rol = 'moderador' where id = 'dddddddd-0000-4000-8000-000000000004';

-- Punto exacto del pedido de A (lejos del seed para no mezclar filas)
-- P = (-12.2000, -77.1000)

-- =====================================================================
-- 1. A publica (publicar ahora es security definer)
-- =====================================================================
set local role authenticated;
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-4000-8000-000000000001","role":"authenticated"}';

select lives_ok($$
  select public.publicar('11111111-0000-4000-8000-00000000000a'::uuid, 'favor_pide', 'Necesito ayuda con compras',
                         -12.2000, -77.1000, 'otro', 'detalle', null, '51911111111')
$$, 'A puede publicar un pedido vía RPC');
select lives_ok($$
  select public.publicar('11111111-0000-4000-8000-00000000000b'::uuid, 'servicio', 'Gasfitería de Ana',
                         -12.2000, -77.1000, 'gasfiteria', null, 's/ 50', '51911111111')
$$, 'A puede publicar un servicio vía RPC');
select is(
  (select count(*)::int from public.publicar('11111111-0000-4000-8000-00000000000a'::uuid, 'favor_pide', 'Necesito ayuda con compras',
                         -12.2000, -77.1000, 'otro', 'detalle', null, '51911111111')),
  1, 'publicar sigue siendo idempotente por client_id');
select throws_ok($$
  insert into public.publicaciones (client_id, autor_id, tipo, titulo, ubicacion)
  values (gen_random_uuid(), 'aaaaaaaa-0000-4000-8000-000000000001', 'emergencia_reporte', 'directo', public.punto(0,0))
$$, '42501', null, 'insert directo en publicaciones bloqueado (solo vía publicar)');

reset role;
select is((select count(*)::int from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a'), 1,
          'el reintento no duplicó la publicación');
select is((select ubicacion from public.perfiles where id = 'aaaaaaaa-0000-4000-8000-000000000001'), null,
          'publicar ya no guarda la última ubicación del vecino');

-- =====================================================================
-- 2. Lectura directa por REST/tablas: anon y authenticated
-- =====================================================================
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';
select throws_ok('select ubicacion from public.publicaciones limit 1', '42501', null, 'anon: publicaciones.ubicacion denegada');
select throws_ok('select contacto  from public.publicaciones limit 1', '42501', null, 'anon: publicaciones.contacto denegada');
select throws_ok('select * from public.publicaciones limit 1',         '42501', null, 'anon: select * en publicaciones denegado');
select throws_ok('select telefono  from public.perfiles limit 1',      '42501', null, 'anon: perfiles.telefono denegado');
select throws_ok('select ubicacion from public.perfiles limit 1',      '42501', null, 'anon: perfiles.ubicacion denegada');
select throws_ok('select ubicacion_aval from public.avales limit 1',   '42501', null, 'anon: avales.ubicacion_aval denegada');
select lives_ok ('select id, titulo, tipo, estado from public.publicaciones limit 1', 'anon: columnas no sensibles legibles');
select lives_ok ('select id, nombre, avatar_url, verificado from public.perfiles limit 1', 'anon: nombre/avatar legibles (embeds de avales/respuestas)');
select throws_ok('select * from public.mi_perfil()', '42501', null, 'anon: mi_perfil() no ejecutable');
select throws_ok('select * from privado.ajustes', '42501', null, 'anon: sal privada inaccesible');
select throws_ok($$update public.publicaciones set estado = 'cerrada'$$, '42501', null, 'anon: sin UPDATE en publicaciones');

set local role authenticated;
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-4000-8000-000000000002","role":"authenticated"}';
select throws_ok('select ubicacion from public.publicaciones limit 1', '42501', null, 'B: publicaciones.ubicacion denegada');
select throws_ok('select contacto  from public.publicaciones limit 1', '42501', null, 'B: publicaciones.contacto denegada');
select throws_ok('select telefono  from public.perfiles limit 1',      '42501', null, 'B: perfiles.telefono denegado');
select throws_ok('select ubicacion_aval from public.avales limit 1',   '42501', null, 'B: avales.ubicacion_aval denegada');
select throws_ok($$select privado.punto_publico(gen_random_uuid(), public.punto(0,0))$$, '42501', null, 'B: no puede invocar el enmascarado');

-- =====================================================================
-- 3. Escalada de privilegios (S1)
-- =====================================================================
select throws_ok($$update public.perfiles set rol = 'moderador' where id = 'bbbbbbbb-0000-4000-8000-000000000002'$$,
                 '42501', null, 'B no puede hacerse moderador');
select throws_ok($$update public.perfiles set verificado = true where id = 'bbbbbbbb-0000-4000-8000-000000000002'$$,
                 '42501', null, 'B no puede auto-verificarse');
select lives_ok ($$update public.perfiles set nombre = 'Beto V.', telefono = '51933333333' where id = 'bbbbbbbb-0000-4000-8000-000000000002'$$,
                 'B sí puede editar su nombre y teléfono');
select is((select telefono from public.mi_perfil()), '51933333333', 'mi_perfil() devuelve el teléfono propio');
select is((select count(*)::int from public.mi_perfil()), 1, 'mi_perfil() solo devuelve una fila (la propia)');
select throws_ok($$update public.publicaciones set ubicacion = public.punto(0,0)$$, '42501', null, 'B no puede mover ubicaciones');
select throws_ok($$update public.publicaciones set tipo = 'emergencia_reporte'$$, '42501', null, 'B no puede cambiar el tipo');

set local request.jwt.claims = '{"sub":"cccccccc-0000-4000-8000-000000000003","role":"authenticated"}';
select throws_ok($$update public.perfiles set rol = 'moderador', verificado = true where id = 'cccccccc-0000-4000-8000-000000000003'$$,
                 '42501', null, 'anónimo C no puede escalar (reproducción del ataque S1)');
select throws_ok($$select public.declarar_emergencia('x', 'otro', -12.2, -77.1)$$, '42501', null, 'C no puede declarar emergencia');

-- =====================================================================
-- 4. RPC publicaciones_cercanas: enmascarado (S2/S3)
-- =====================================================================
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-4000-8000-000000000002","role":"authenticated"}';

select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) between 49.5 and 150.5
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, true, 100,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a')) c),
  'B ve el pedido de A desplazado entre 50 y 150 m');
select is(
  (select c.contacto from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, true, 100,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a')) c),
  null, 'B no ve el contacto del pedido de A');
select ok(
  (select c.distancia_m >= 49 from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, true, 100,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a')) c),
  'distancia_m se calcula sobre el punto público (no revela 0 m al consultar desde el punto exacto)');
select is(
  (select count(*)::int from public.publicaciones_cercanas(-12.2000, -77.1000, 40, array['favor_pide'])),
  0, 'filtro de radio usa el punto público: radio 40 m centrado en el punto exacto no lo encuentra');
select is(
  (select count(*)::int from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, array['favor_pide'])),
  1, 'con radio normal (1 km) el pedido sí aparece');
select ok(
  (select (a.lat, a.lng) = (b.lat, b.lng)
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, array['favor_pide']) a,
          public.publicaciones_cercanas(-12.2001, -77.1001, 1000, array['favor_pide']) b),
  'el desplazamiento es determinístico (no se puede promediar)');
-- el jitter antiguo (md5 del id) ya no permite recuperar el punto exacto
select ok(
  (select extensions.ST_Distance(
            public.punto(c.lat - (((('x' || substr(md5(c.id::text), 1, 8))::bit(32)::int % 180) - 90) * 0.000009),
                         c.lng - (((('x' || substr(md5(c.id::text), 9, 8))::bit(32)::int % 180) - 90) * 0.000009)),
            public.punto(-12.2000, -77.1000)) > 10
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, array['favor_pide']) c),
  'restar el jitter md5(id) antiguo ya no revela la ubicación exacta');

-- servicio: contacto público (RF-06) pero ubicación APROXIMADA desde
-- 20261108010000 (RNF-10). Antes era exacta.
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) between 49.5 and 150.5
          and c.contacto = '51911111111'
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, true, 100,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000b')) c),
  'servicio: B ve contacto y ubicación aproximada (RNF-10)');

-- anon (sin sesión) también recibe la versión enmascarada
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) between 49.5 and 150.5
          and c.contacto is null
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, array['favor_pide']) c),
  'anon: pedido enmascarado y sin contacto');

-- autor: exacto
set local role authenticated;
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-4000-8000-000000000001","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) < 0.5
          and c.contacto = '51911111111' and c.es_mia
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, array['favor_pide']) c),
  'autor: ve su propio pedido exacto y con contacto');

-- moderador: exacto (coordinación de emergencias)
set local request.jwt.claims = '{"sub":"dddddddd-0000-4000-8000-000000000004","role":"authenticated"}';
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) < 0.5
          and c.contacto = '51911111111'
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, array['favor_pide']) c),
  'moderador: ve ubicación exacta y contacto');

-- B se compromete a ayudar -> pasa a autorizado (comportamiento conservado)
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-4000-8000-000000000002","role":"authenticated"}';
select lives_ok($$
  insert into public.respuestas (publicacion_id, usuario_id, tipo)
  values ((select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a'),
          'bbbbbbbb-0000-4000-8000-000000000002', 'voy_en_camino')
$$, 'B responde "voy en camino"');
select ok(
  (select extensions.ST_Distance(public.punto(c.lat, c.lng), public.punto(-12.2000, -77.1000)) < 0.5
          and c.contacto = '51911111111' and c.estado = 'en_atencion'
     from public.publicaciones_cercanas(-12.2000, -77.1000, 1000, null, false, 100,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a')) c),
  'B tras responder: ubicación exacta + contacto; estado en_atencion (trigger intacto)');

-- =====================================================================
-- 5. avalar y cambio de estado
-- =====================================================================
select ok(
  (public.avalar((select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a'), -12.2050, -77.1050, 'conozco a Ana') ->> 'ok')::boolean,
  'B (verificado, cerca) puede avalar');
select throws_ok($$
  select public.avalar((select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000b'), -12.3000, -77.1000)
$$, 'AY004', null, 'avalar a > 3 km sigue rechazado (AY004)');
reset role;
select is((select ubicacion from public.perfiles where id = 'bbbbbbbb-0000-4000-8000-000000000002'), null,
          'avalar ya no guarda la última ubicación del vecino');
set local role authenticated;
set local request.jwt.claims = '{"sub":"cccccccc-0000-4000-8000-000000000003","role":"authenticated"}';
select throws_ok($$
  select public.avalar((select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000b'), -12.2, -77.1)
$$, 'AY001', null, 'anónimo no verificado no puede avalar (AY001)');
select lives_ok($$select id, comentario, creado_en, usuario_id from public.avales$$, 'lista de avales legible sin ubicacion_aval');

-- B intenta cerrar la publicación de A: RLS la filtra (0 filas)
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-4000-8000-000000000002","role":"authenticated"}';
update public.publicaciones set estado = 'cerrada' where client_id = '11111111-0000-4000-8000-00000000000a';
set local request.jwt.claims = '{"sub":"aaaaaaaa-0000-4000-8000-000000000001","role":"authenticated"}';
select is(
  (select c.estado from public.publicaciones_cercanas(0, 0, 1, null, false, 1,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a')) c),
  'en_atencion', 'B no pudo cambiar el estado de la publicación de A');
select lives_ok($$update public.publicaciones set estado = 'resuelta' where client_id = '11111111-0000-4000-8000-00000000000a'$$,
                'A puede marcar su pedido como resuelto (cambiarEstado)');
select is(
  (select c.estado from public.publicaciones_cercanas(0, 0, 1, null, false, 1,
          (select id from public.publicaciones where client_id = '11111111-0000-4000-8000-00000000000a')) c),
  'resuelta', 'el estado quedó en resuelta');

-- =====================================================================
-- 6. Emergencias: el ciclo del moderador sigue funcionando
-- =====================================================================
set local request.jwt.claims = '{"sub":"dddddddd-0000-4000-8000-000000000004","role":"authenticated"}';
select lives_ok($$select public.declarar_emergencia('Sismo de prueba', 'sismo', -12.2, -77.1, 3000)$$, 'moderador declara emergencia');
select is((select count(*)::int from public.emergencia_activa_en(-12.2, -77.1)), 1, 'emergencia activa visible');
set local request.jwt.claims = '{"sub":"bbbbbbbb-0000-4000-8000-000000000002","role":"authenticated"}';
select lives_ok($$
  select public.publicar(gen_random_uuid(), 'emergencia_reporte', 'Familia atrapada', -12.2010, -77.1010, 'otro', null, null, '51922222222', 3000,
                         3::smallint, (select id from public.emergencia_activa_en(-12.2, -77.1)))
$$, 'vecino envía reporte SOS durante la emergencia');
set local request.jwt.claims = '{"sub":"dddddddd-0000-4000-8000-000000000004","role":"authenticated"}';
select lives_ok($$select public.cerrar_emergencia((select id from public.emergencia_activa_en(-12.2, -77.1)))$$, 'moderador cierra la emergencia');
reset role;
select is((select estado from public.publicaciones where titulo = 'Familia atrapada'), 'cerrada', 'cerrar la emergencia cierra sus reportes SOS');

select * from finish();
rollback;
