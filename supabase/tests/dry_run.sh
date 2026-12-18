#!/usr/bin/env bash
# Prueba en seco: aplica la migración de privacidad + las pruebas pgTAP dentro de
# UNA transacción que termina en ROLLBACK. No deja cambios en la base.
# Solo para Supabase LOCAL (contenedor docker de `supabase start`).
set -euo pipefail
cd "$(dirname "$0")/../.."
CONT="${AYNI_DB_CONTAINER:-supabase_db_hackathon-comercio}"
# Migraciones desde privacidad en adelante, en orden; luego cada prueba.
MIGS=(
  "supabase/migrations/20261107190000_privacidad_y_permisos.sql"
  "supabase/migrations/20261108010000_ubicacion_aproximada_y_orden_distancia.sql"
  "supabase/migrations/20261108020000_publicar_validado.sql"
  "supabase/migrations/20261108030000_sos_desaparecido.sql"
)
TESTS=(
  "supabase/tests/privacidad_permisos.test.sql"
  "supabase/tests/ubicacion_aproximada.test.sql"
  "supabase/tests/publicar_validado.test.sql"
  "supabase/tests/sos_desaparecido.test.sql"
)
{
  echo "\\set ON_ERROR_STOP 1"
  echo "begin;"
  cat "${MIGS[@]}"
  # pgTAP admite un solo plan por transacción: uno común para todas
  echo "create extension if not exists pgtap with schema extensions;"
  echo "set local search_path = public, extensions;"
  echo "select no_plan();"
  # cuerpo de cada prueba sin su propio begin/rollback/plan/finish
  for t in "${TESTS[@]}"; do
    echo "reset role;"
    echo "\\echo '# == $t'"
    sed -e '/^begin;$/d' -e '/^rollback;$/d' \
        -e '/^select no_plan();$/d' -e '/^select \* from finish();$/d' "$t"
  done
  echo "select * from finish();"
  echo "rollback;"
} | docker exec -i "$CONT" psql -X -q -U postgres -d postgres -v ON_ERROR_STOP=1 -At
