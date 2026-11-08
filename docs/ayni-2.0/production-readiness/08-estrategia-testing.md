# 08 · Estrategia de pruebas

## 8.1 Inventario actual (HEAD `5f4f2df`, medido 2026-11-08)

| Tipo | Cantidad | Ejecución | Resultado |
|---|---|---|---|
| Unitarias + widget | 48 archivos `_test.dart`, 11 059 líneas | `flutter test` | **466 pasan / 0 fallan** |
| Integración con Supabase local | 4 archivos, **16 pruebas** `skip: saltar` cuando no hay `--dart-define` de Supabase local (`supabase_local_test` 3, `sync_supabase_local_test` 5, `descarga_sesion…` 1, `paso6…` 7) | `flutter test test/integration --dart-define-from-file=env/local.json` | último 16/0/0 en `6886781`; **no repetido** en `5f4f2df` |
| pgTAP (backend) | 104 aserciones | `npx supabase test db` | 0 fallos en `6886781` |
| Realtime | `supabase/tests/realtime_probe.cjs` | manual | S4 verificado en `20261107190000` |
| `integration_test/` (dispositivo) | 1 archivo | `flutter test integration_test -d <device>` | no ejecutado en esta fase |
| Scripts de dispositivo | `tool/e2e_sync_emulador.py`, `verificar_persistencia_android.sh`, `prueba_fisica_nearby.sh` | manual | sin registro reciente |
| Accesibilidad | `letra_200_test` 28, `accesibilidad_test` 7 pantallas, `semantica_acciones_test`, `sistema_diseno_test` | en `flutter test` | pasan |
| Seguridad | `env_test` (rechaza service_role, exige HTTPS), `cifrado_test`, pgTAP RLS | en suite | pasan |

Las 16 omitidas **no** son deuda: son integración que necesita Supabase local; el reporte debe decir siempre «466/16/0», no «466 verdes» a secas.

## 8.2 Pirámide objetivo

| Nivel | Qué cubre | Cuándo corre | Puerta |
|---|---|---|---|
| U — unitaria/widget | lógica, estados, 200 %, semántica, errores en español | cada commit (CI) | 0 fallos, 0 omitidas nuevas |
| I — integración local | RPC, RLS, sync, duplicados, descarga de sesión | cada PR (CI con `supabase start`) | 16+/0 |
| DB — pgTAP | RLS, SECURITY DEFINER, validaciones | cada cambio en `supabase/` | 0 fallos |
| S — seguridad | `env_test`, grep de secretos (gitleaks), `flutter pub outdated`/OSV | cada PR | 0 hallazgos críticos |
| E — emulador | `integration_test/`, `e2e_sync_emulador.py` | nightly / antes de cada tag | pasa |
| F — físico | matriz 05 §5.4 + offline 04 §4.4 | antes de cada beta | tabla firmada con fecha, modelo, SHA |
| Humano | guion 06 §6.3 | Fase E | informe |

## 8.3 Huecos a cubrir (ordenados por prioridad del encargo)

| ID | Pri. | Prueba que falta | Nivel |
|---|---|---|---|
| T-01 | P0 | Repetir integración local en `5f4f2df` | I |
| T-02 | P0 | Cerrar sesión con pendientes: aviso, marcado `fallida/sesion_cerrada`, cancelar (OFF-01) | U |
| T-03 | P0 | Matriz offline en físico (10 escenarios) | F |
| T-04 | P1 | Servidor rechaza precio en favores (`publicar_validado.sql:99,123,131-135`) — hoy lo acepta | DB + I |
| T-05 | P1 | `respuestas.client_id` idempotencia en servidor | DB |
| T-06 | P1 | Realtime no filtra columnas protegidas (regresión S4) automatizado en pgTAP o `realtime_probe` | DB |
| T-07 | P1 | Reinstalación con Keystore distinto → base reiniciada + aviso | F |
| T-08 | P1 | Permisos denegados: ubicación, Bluetooth; la app sigue utilizable | E + F |
| T-09 | P2 | `androidTapTargetGuideline` + `textContrastGuideline` en todas las rutas | U |
| T-10 | P2 | Navegación por teclado SOS/Publicar | U |
| T-11 | P2 | `SQLITE_FULL`, `quick_check` | U |
| T-12 | BLOQ. | Nearby entre dos Android físicos (`tool/prueba_fisica_nearby.sh`) | F — falta hardware |

## 8.4 Reglas de reporte

- Todo informe de pruebas da **pasan / omitidas / fallan** y el SHA.
- Un escenario de dispositivo cuenta solo con: fecha, modelo, Android, SHA del APK, resultado y quién lo ejecutó.
- «Probado en emulador» nunca se escribe como «probado en teléfono».
- Nearby, mesh y cualquier P2P: solo «VERIFICADO» con dos o más teléfonos físicos.
