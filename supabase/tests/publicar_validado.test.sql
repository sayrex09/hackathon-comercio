-- =====================================================================
-- Ayni · pgTAP: publicar con plantillas, validación del servidor (RF-07,
-- RNF-03). Migración 20261108020000.
-- Ejecutar con supabase/tests/dry_run.sh (transacción + ROLLBACK, local).
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', 'eeeeeeee-0000-4000-8000-000000000055', 'authenticated', 'authenticated',
        'e3@test.local', '{"full_name":"Elena"}', false, now(), now());

set local role authenticated;
set local request.jwt.claims = '{"sub":"eeeeeeee-0000-4000-8000-000000000055","role":"authenticated"}';

-- Plantilla pura: sin detalle, sin precio, sin teléfono (cero teclado)
select lives_ok($$
  select public.publicar('33333333-0000-4000-8000-0000000000b1'::uuid, 'servicio', 'Gasfitería a domicilio',
                         -12.4000, -77.3000, 'gasfiteria')
$$, 'plantilla sin escribir nada más: se acepta');
select lives_ok($$
  select public.publicar('33333333-0000-4000-8000-0000000000b2'::uuid, 'favor_pide', 'Necesito ayuda con las compras',
                         -12.4000, -77.3000, 'ayuda_temporal')
$$, 'favor con plantilla: se acepta');

select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', 'Algo raro', -12.4, -77.3, 'herido')
$$, 'AY010', null, 'categoría de emergencia en un servicio: AY010');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', 'Algo raro', -12.4, -77.3, 'inventada')
$$, 'AY010', null, 'categoría inexistente: AY010');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'spam', 'Algo raro', -12.4, -77.3, 'otro')
$$, 'AY014', null, 'tipo inexistente: AY014');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', '   ', -12.4, -77.3, 'otro')
$$, 'AY011', null, 'título solo con espacios: AY011');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', null, -12.4, -77.3, 'otro')
$$, 'AY011', null, 'título nulo: AY011 (no un 23502 sin mensaje)');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', repeat('a', 81), -12.4, -77.3, 'otro')
$$, 'AY011', null, 'título de 81 letras: AY011');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', 'Gasfitería', -12.4, -77.3, 'gasfiteria',
                         null, null, 'llámame')
$$, 'AY012', null, 'teléfono con letras: AY012');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', 'Gasfitería', -12.4, -77.3, 'gasfiteria',
                         null, repeat('S', 41))
$$, 'AY013', null, 'precio de 41 caracteres: AY013');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', 'Gasfitería', -12.4, -77.3, 'gasfiteria',
                         repeat('d', 1001))
$$, 'AY015', null, 'detalle de 1001 caracteres: AY015');

-- Normalización: espacios del título y separadores del teléfono
select lives_ok($$
  select public.publicar('33333333-0000-4000-8000-0000000000b3'::uuid, 'servicio', '  Electricista   a   domicilio ',
                         -12.4000, -77.3000, 'electricidad', null, null, '(01) 987 654-321')
$$, 'título con espacios de más y teléfono con separadores: se acepta');
select is(
  (select c.titulo || ' | ' || c.contacto
     from public.publicaciones_cercanas(-12.4000, -77.3000, 1000, null, true, 100,
          (select id from public.publicaciones where client_id = '33333333-0000-4000-8000-0000000000b3')) c),
  'Electricista a domicilio | 01987654321',
  'se guardan normalizados');

-- El reintento idempotente sigue funcionando con la validación
select is(
  (select count(*)::int from public.publicar('33333333-0000-4000-8000-0000000000b1'::uuid, 'servicio',
          'Gasfitería a domicilio', -12.4000, -77.3000, 'gasfiteria')),
  1, 'reintento con el mismo client_id: idempotente');

-- La lista de categorías no es legible por la API
select throws_ok($$ select count(*) from privado.categorias_publicacion $$,
  '42501', null, 'authenticated no lee privado.categorias_publicacion');

select * from finish();
rollback;
