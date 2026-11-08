# 03 · Auditoría de backend (Supabase / PostgreSQL / RLS)

## 3.1 Inventario

| Elemento | Valor |
|---|---|
| Migraciones | 7 archivos en `supabase/migrations/` (`000000_init` … `20261107190000_privacidad_y_permisos`) |
| Tablas | `publicaciones`, `respuestas`, `vistos_buenos`, `moderadores`, `perfiles`, `alertas_busqueda` (+ `sos` dentro de `publicaciones` por tipo) |
| RPC | `publicar_validado`, `responder_validado`, `confirmar_sos`, `dar_visto_bueno`, `crear_alerta_busqueda`, `retirar_alerta_busqueda` (SECURITY DEFINER con `search_path` fijo) |
| Pruebas | pgTAP `supabase/tests/*.sql` (104 aserciones, 0 fallos en `6886781`), `realtime_probe.cjs` |
| Local | `supabase_db_hackathon-comercio` activo, REST `127.0.0.1:54321` |
| Remoto dev | `nuvdgkcbtdknjrtuxurm`: `auth/v1/health` 200, **0/7 tablas** (`PGRST205` en todas) |

## 3.2 Matriz (§6 del encargo)

| Punto | Estado | Evidencia |
|---|---|---|
| RLS en todas las tablas | VERIFICADO (I): `ENABLE ROW LEVEL SECURITY` en las 6 (`init.sql:441-446`); `alertas_busqueda` en `040000` | grep `row level security` → 7 |
| `FORCE ROW LEVEL SECURITY` | No usada. Aceptable: el dueño de tabla es `postgres`, no expuesto a PostgREST | — |
| Privilegios por columna | VERIFICADO (I): `REVOKE SELECT` + `GRANT` por columna para `anon`/`authenticated` en `publicaciones` y `respuestas`; teléfono oculto (`20261107190000` S1–S3) | pgTAP `privacidad_test.sql` |
| Realtime | VERIFICADO (I): tablas **fuera** de `supabase_realtime` (S4 de la misma migración, probado con `realtime_probe.cjs`); la app no usa realtime | `supabase/tests/realtime_probe.cjs` |
| `SECURITY DEFINER` | VERIFICADO (L): todas con `SET search_path = public, pg_temp` y `REVOKE … FROM PUBLIC` + `GRANT EXECUTE TO authenticated`; validan `auth.uid()` dentro | `publicar_validado.sql`, `init.sql` |
| Escalada de privilegios | VERIFICADO (I): tabla `moderadores` solo lectura por RLS; alta de moderador solo por SQL de admin (`42501` probado) | pgTAP |
| Coordenadas | VERIFICADO (I): servidor guarda punto desplazado 50–150 m (`010000`); exacto solo en SOS y solo visible a quien confirma | `ubicacion_aproximada.test` |
| Idempotencia | VERIFICADO (I): `client_id UNIQUE` + `ON CONFLICT DO NOTHING` / devolver existente | `init.sql:86,310` |
| Validación de SOS | VERIFICADO (I): `publicar_validado` exige tipo, coords en Perú, texto; `confirmar_sos` solo `authenticated` distinto del autor | pgTAP |
| Límites de solicitudes | **PENDIENTE (P1):** no hay rate-limit por usuario en RPC; auth anónima depende del límite de Supabase (30/h por IP en plan Free) | — |
| Índices | VERIFICADO (L): `publicaciones(creado_en desc)`, `(tipo, estado)`, `respuestas(publicacion_id)`, `client_id` únicos | `init.sql` |
| Rendimiento consultas | VERIFICADO PARCIALMENTE: volúmenes de prueba pequeños; sin `EXPLAIN` sobre datos realistas | — |
| Storage de archivos | VERIFICADO: la app **no sube** fotos a Storage (fotos de familia solo locales). Sin buckets. | grep `storage.from` → 0 |
| Auditoría de acciones sensibles | PENDIENTE (P2): no hay tabla de auditoría para moderación/retirada de alertas | — |
| Favores con precio | **PENDIENTE (P1):** la UI dice «sin dinero» pero `publicar_validado.sql:99,123,131-135` acepta `precio_ref` en tipo `favor` | notas-A |
| `respuestas.client_id` obligatorio | PENDIENTE (P2): nullable; la app siempre lo envía | `init.sql` |

## 3.3 Compatibilidad con la web beta (`main`)

La web comparte `publicaciones`, `respuestas`, `vistos_buenos`. Las migraciones `040000` y `050000` y `20261107190000` son **aditivas** (tablas/funciones nuevas, revocación de columnas sensibles). Riesgo: si la web leía `telefono_contacto` por SELECT directo, S1–S3 se lo quitan. Verificar en `main` antes de `db push` a un entorno compartido: `git grep -n telefono main -- 'web/**'`.

## 3.4 Bloqueador P0-1: no hay staging

El remoto `nuvdgkcbtdknjrtuxurm` está vacío (tiene auth, no tiene esquema). Hasta que no se aplique el esquema, **la Fase C no puede empezar** y ninguna prueba contra remoto es posible.

Propuesta (requiere autorización explícita del usuario; no se ejecuta en esta fase):

```bash
cd ~/Desktop/Devin/hackathon-comercio
npx supabase link --project-ref nuvdgkcbtdknjrtuxurm   # ya hecho
npx supabase db push --dry-run                           # 1) listar qué aplicaría
npx supabase db push                                     # 2) solo con «sí» explícito
npx supabase db reset --linked                           # NO: destructivo, descartado
```

Reversión: cada migración tiene su `down` manual documentado en `docs/seguridad/2026-11-07-privacidad-y-permisos.md` y en pgTAP (prueba de reversión). Impacto: el proyecto está vacío → no hay datos que perder.

## 3.5 Acciones

| ID | Prioridad | Acción | Prueba |
|---|---|---|---|
| BE-01 | P0 | `db push` a remoto dev tras aprobación → convierte `nuvdgkcbtdknjrtuxurm` en **staging** | `check_remote_tables.py` 7/7; `flutter test test/integration` con `env/remoto.json` |
| BE-02 | P1 | Migración `060000_favores_sin_precio`: `RAISE EXCEPTION` si `tipo='favor' AND precio_ref IS NOT NULL` | pgTAP nuevo + widget test existente |
| BE-03 | P1 | Rate-limit por usuario en `publicar_validado` (p. ej. ≤ 20 publicaciones/h, SOS exento) | pgTAP |
| BE-04 | P2 | `respuestas.client_id NOT NULL` tras backfill | pgTAP |
| BE-05 | P2 | Tabla `auditoria` para moderación y retirada de alertas | pgTAP |
