#!/usr/bin/env bash
# Borra en Supabase LOCAL exactamente los usuarios anotados por
# test/integration/supabase_local_test.dart (build/prueba_local_uids.txt).
set -euo pipefail
cd "$(dirname "$0")/.."
CONT="${SUPABASE_DB_CONTAINER:-supabase_db_hackathon-comercio}"
F=build/prueba_local_uids.txt
[ -s "$F" ] || { echo "nada que limpiar"; exit 0; }
grep -qvE '^[0-9a-f-]{36}$' "$F" && { echo "uid inválido en $F" >&2; exit 1; }
LISTA=$(sed "s/.*/'&'/" "$F" | paste -sd,)
docker exec -i "$CONT" psql -U postgres -v ON_ERROR_STOP=1 -At \
  -c "delete from auth.users where id in ($LISTA) returning id;"
rm -f "$F"
