#!/usr/bin/env bash
# Borra en Supabase LOCAL exactamente lo anotado por las pruebas de
# integración (test/integration/*_local_test.dart):
#   build/prueba_local_emergencias.txt -> public.emergencias (no caen en
#     cascada: creado_por es "on delete set null")
#   build/prueba_local_uids.txt        -> auth.users (en cascada perfiles,
#     publicaciones, respuestas y avales)
set -euo pipefail
cd "$(dirname "$0")/.."
CONT="${SUPABASE_DB_CONTAINER:-supabase_db_hackathon-comercio}"

borrar() { # archivo tabla
  local f=$1 tabla=$2 lista
  [ -s "$f" ] || { echo "$tabla: nada que limpiar"; return 0; }
  grep -qvE '^[0-9a-f-]{36}$' "$f" && { echo "id inválido en $f" >&2; exit 1; }
  lista=$(sed "s/.*/'&'/" "$f" | paste -sd,)
  docker exec -i "$CONT" psql -U postgres -v ON_ERROR_STOP=1 -At \
    -c "delete from $tabla where id in ($lista) returning id;"
  rm -f "$f"
}

borrar build/prueba_local_emergencias.txt public.emergencias
borrar build/prueba_local_uids.txt auth.users
