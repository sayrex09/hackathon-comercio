-- =====================================================================
-- Ayni · pgTAP: SOS «persona desaparecida». Migración 20261108030000.
-- Ejecutar con supabase/tests/dry_run.sh (transacción + ROLLBACK, local).
-- =====================================================================
begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select no_plan();

insert into auth.users (instance_id, id, aud, role, email, raw_user_meta_data, is_anonymous, created_at, updated_at)
values ('00000000-0000-0000-0000-000000000000', 'eeeeeeee-0000-4000-8000-000000000077', 'authenticated', 'authenticated',
        'd1@test.local', '{"full_name":"Dora"}', false, now(), now());

set local role authenticated;
set local request.jwt.claims = '{"sub":"eeeeeeee-0000-4000-8000-000000000077","role":"authenticated"}';

select lives_ok($$
  select public.publicar('44444444-0000-4000-8000-0000000000d1'::uuid, 'emergencia_reporte',
                         'Desaparecido/a: Rosa (72 años)', -12.4000, -77.3000, 'desaparecido',
                         'Señas: cicatriz en la mano. Último lugar conocido: la ubicación de este reporte.',
                         null, null, 3000, 3::smallint)
$$, 'SOS desaparecido: se acepta');
select is(
  (select categoria || '|' || radio_m || '|' || urgencia from public.publicaciones
    where client_id = '44444444-0000-4000-8000-0000000000d1'),
  'desaparecido|3000|3', 'se guarda con su categoría, radio y urgencia');
select is(
  (select count(*)::int from public.publicar('44444444-0000-4000-8000-0000000000d1'::uuid, 'emergencia_reporte',
          'Desaparecido/a: Rosa (72 años)', -12.4000, -77.3000, 'desaparecido')),
  1, 'reintento con el mismo client_id: idempotente');
select is(
  (select count(*)::int from public.publicaciones where client_id = '44444444-0000-4000-8000-0000000000d1'),
  1, 'el reintento no duplica');

select throws_ok($$
  select public.publicar(gen_random_uuid(), 'servicio', 'Busco a alguien', -12.4, -77.3, 'desaparecido')
$$, 'AY010', null, 'desaparecido en un servicio: AY010');
select throws_ok($$
  select public.publicar(gen_random_uuid(), 'emergencia_recurso', 'Busco a alguien', -12.4, -77.3, 'desaparecido')
$$, 'AY010', null, 'desaparecido en un recurso: AY010');

select * from finish();
rollback;
