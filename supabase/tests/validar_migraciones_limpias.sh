#!/usr/bin/env bash
# Valida las migraciones de supabase/migrations sobre un Postgres de Supabase
# LIMPIO y desechable: el mismo estado de partida que un proyecto nuevo en la nube.
#
#   1. Arranca un contenedor efímero (misma imagen que `supabase start`), sin puertos publicados.
#   2. Aplica TODAS las migraciones en orden, cada una en su propia transacción (como `db push`).
#   3. Ejecuta las pruebas pgTAP de supabase/tests/*.test.sql (cada una con su begin/rollback).
#   4. Prueba la reversibilidad: aplica supabase/rollback/*.down.sql en orden inverso y vuelve
#      a aplicar las migraciones correspondientes; repite las pruebas.
#   5. Deja un volcado del esquema `public` en $AYNI_VALIDACION_DUMP (si se define) y destruye el contenedor.
#
# No toca la base local ni la nube. No necesita credenciales.
set -euo pipefail
cd "$(dirname "$0")/../.."
IMG="${AYNI_PG_IMAGE:-public.ecr.aws/supabase/postgres:17.11.0.011}"
CONT="ayni_validacion_$$"
trap 'docker rm -f "$CONT" >/dev/null 2>&1 || true' EXIT

psql_c() { docker exec -i "$CONT" psql -X -q -U postgres -d postgres -v ON_ERROR_STOP=1 -At "$@"; }

docker run -d --name "$CONT" -e POSTGRES_PASSWORD="$(head -c 18 /dev/urandom | base64)" "$IMG" >/dev/null
for _ in $(seq 1 60); do
  docker exec "$CONT" pg_isready -U postgres -h 127.0.0.1 >/dev/null 2>&1 && break; sleep 2
done
sleep 5  # la imagen reinicia una vez tras sus scripts de init
for _ in $(seq 1 30); do psql_c -c "select 1" >/dev/null 2>&1 && break; sleep 2; done

# La imagen trae el esquema auth "heredado"; GoTrue (nube y `supabase start`) lo amplía al
# arrancar. Se emula SOLO en este contenedor desechable lo que usan migraciones y pruebas:
#  - auth.users.is_anonymous (trigger de perfiles, acceso anónimo)
#  - auth.uid()/role()/jwt() leyendo request.jwt.claims (las versiones heredadas solo leen
#    request.jwt.claim.sub, que PostgREST ya no envía)
docker exec -i "$CONT" psql -X -q -U supabase_admin -d postgres -v ON_ERROR_STOP=1 <<'SQL'
alter table auth.users add column if not exists is_anonymous boolean not null default false;
create or replace function auth.uid() returns uuid language sql stable as $$
  select coalesce(nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub'))::uuid $$;
create or replace function auth.role() returns text language sql stable as $$
  select coalesce(nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role'))::text $$;
create or replace function auth.jwt() returns jsonb language sql stable as $$
  select coalesce(nullif(current_setting('request.jwt.claim', true), ''),
    nullif(current_setting('request.jwt.claims', true), ''))::jsonb $$;
SQL

# Historial de migraciones como lo lleva el CLI (`db push` inserta una fila por versión).
psql_c -c "create schema if not exists supabase_migrations;
  create table if not exists supabase_migrations.schema_migrations
    (version text primary key, statements text[], name text);" >/dev/null

aplicar() {  # aplica un .sql en una transacción propia (+ registro de versión si es migración)
  local f="$1" base v registro=""
  base=$(basename "$f"); v="${base%%_*}"
  case "$f" in
    supabase/migrations/*) registro="insert into supabase_migrations.schema_migrations(version, name)
      values ('$v', '$(basename "$base" .sql | cut -d_ -f2-)');" ;;
    supabase/rollback/*)   registro="delete from supabase_migrations.schema_migrations where version = '$v';" ;;
  esac
  { echo "begin;"; cat "$f"; echo; echo "$registro"; echo "commit;"; } | psql_c >/dev/null
  echo "  ok  $base"
}

historial() { echo "  historial: $(psql_c -c "select coalesce(string_agg(version, ' ' order by version), '(vacío)') from supabase_migrations.schema_migrations")"; }

pruebas() {
  local fallos=0 total=0
  for t in supabase/tests/*.test.sql; do
    salida=$({ echo "create extension if not exists pgtap with schema extensions;"; echo "set search_path = public, extensions;"; cat "$t"; } | psql_c 2>&1) || { echo "  ERROR en $t"; echo "$salida" | tail -5; exit 1; }
    ok=$(grep -c '^ok ' <<<"$salida" || true); ko=$(grep -c '^not ok ' <<<"$salida" || true)
    total=$((total + ok + ko)); fallos=$((fallos + ko))
    printf '  %-45s %3d ok, %d fallos\n' "$(basename "$t")" "$ok" "$ko"
    [ "$ko" -eq 0 ] || grep -A3 '^not ok ' <<<"$salida"
  done
  echo "  TOTAL: $total aserciones, $fallos fallos"
  [ "$fallos" -eq 0 ]
}

echo "== 1) Migraciones sobre base limpia ($IMG)"
for m in supabase/migrations/*.sql; do aplicar "$m"; done
historial
echo "== 2) Pruebas pgTAP"
pruebas

echo "== 3) Reversibilidad: down en orden inverso + up de nuevo"
mapfile -t DOWNS < <(ls supabase/rollback/*.down.sql | sort -r)
for d in "${DOWNS[@]}"; do aplicar "$d"; done
historial
for d in $(printf '%s\n' "${DOWNS[@]}" | sort); do
  aplicar "supabase/migrations/$(basename "$d" .down.sql).sql"
done
historial
echo "== 4) Pruebas pgTAP tras el ciclo down/up"
pruebas

if [ -n "${AYNI_VALIDACION_DUMP:-}" ]; then
  docker exec "$CONT" pg_dump -U postgres -d postgres --schema-only --schema=public --no-owner --no-privileges > "$AYNI_VALIDACION_DUMP"
  echo "== esquema public volcado en $AYNI_VALIDACION_DUMP"
fi
echo "VALIDACIÓN OK"
