#!/usr/bin/env bash
# Prueba en seco: aplica la migración de privacidad + las pruebas pgTAP dentro de
# UNA transacción que termina en ROLLBACK. No deja cambios en la base.
# Solo para Supabase LOCAL (contenedor docker de `supabase start`).
set -euo pipefail
cd "$(dirname "$0")/../.."
CONT="${AYNI_DB_CONTAINER:-supabase_db_hackathon-comercio}"
MIG="supabase/migrations/20261107190000_privacidad_y_permisos.sql"
TEST="supabase/tests/privacidad_permisos.test.sql"
{
  echo "\\set ON_ERROR_STOP 1"
  echo "begin;"
  cat "$MIG"
  # cuerpo de la prueba sin su propio begin/rollback
  sed -e '/^begin;$/d' -e '/^rollback;$/d' "$TEST"
  echo "rollback;"
} | docker exec -i "$CONT" psql -X -q -U postgres -d postgres -v ON_ERROR_STOP=1 -At
