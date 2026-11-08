# 01 · Arquitectura actual

Rama `integracion/v4-controlada` @ `5f4f2df` (2026-11-08). Comparación con ramas: 24 commits por delante de `flutter/ayni-2.0`; `flutter/ayni-2.0` tiene 1 commit que no está aquí (`1e8fc01`, Perfil local, superado por decisión del usuario). `main` es la web beta y no se toca.

## Tamaño

| Métrica | Valor |
|---|---|
| Dart en `lib/` | 35 441 líneas (13 799 son `*.g.dart` generados por drift) |
| Dart en `test/` | 11 059 líneas, 48 archivos `_test.dart` |
| `integration_test/` | 1 archivo |
| Archivos > 600 líneas (no generados) | `familiar_form_screen.dart` 1055, `inicio_screen.dart` 730, `familia_repository.dart` 728, `sync_engine.dart` 668, `nearby_communication_service.dart` 610 |

## Capas (estado real)

```
lib/
  app/            router (go_router), shell (4 pestañas), tema
  core/           config (env), db (drift + sqlite3mc), errores, location,
                  modos (normal / sin internet / emergencia), nearby, supabase, sync
  features/<f>/   application · data · domain · presentation
                  auth, ayuda, busqueda, community, emergencia, familia, mapa,
                  moderacion, onboarding
  shared/         widgets ayni_* (Rediseño v4), ui
```

| Principio | Estado | Evidencia |
|---|---|---|
| Separación presentation / application / domain / infrastructure | VERIFICADO PARCIALMENTE | `features/*` siguen el patrón; `core/sync` y `core/nearby` mezclan dominio e infraestructura en el mismo paquete |
| Presentación sin acceso directo a infraestructura | VERIFICADO PARCIALMENTE | Solo 2 pantallas importan `supabase_flutter`/`drift` directamente: `auth/presentation/formulario_cuenta.dart`, `familia/presentation/familia_widgets.dart` |
| Dependencias explícitas / inyección | VERIFICADO | Riverpod 3.5.0; `main.dart:46-55` inyecta `SharedPreferences`, cliente Supabase, base de datos y `baseReiniciada` por `overrides`; tests usan `FakeAuthRepository`, transporte Nearby falso, servidor falso idempotente (`api_remota.dart:10`) |
| Interfaces comprobables | VERIFICADO | `ApiRemota`, `TransporteNearby`, `AlmacenClaves`, `MeshRelayEngine` son abstractas |
| Gestión consistente de errores | VERIFICADO (U) | `core/errores/texto_error.dart` (`textoDeError`) desde `de42fd9`; 0 `print(`/`debugPrint(` en `lib/` |
| Modelos de dominio claros | VERIFICADO PARCIALMENTE | `emergencia/domain`, `community/domain`, `busqueda/domain` existen; `sync/modo.dart` hace de dominio del estado de conexión |
| Estado | VERIFICADO | Riverpod; `AsyncValue` en pantallas; sin `setState` en lógica de negocio relevante (lectura) |
| Navegación | VERIFICADO | `go_router` 18.1.3 con rutas declaradas en `app/router.dart` |

## Flujo de datos

```
UI ──► providers (Riverpod) ──► ColaOffline (drift, cifrado) ──► SyncEngine ──► ApiSupabase (RPC)
                                        ▲                             │
                                        └── descarga/fusión por client_id ◄┘
SOS ──► ColaOffline + (opt-in) NearbyCommunicationService ──► nearby_connections (GMS)
Mi familia ──► FamiliaDatabase (archivo cifrado aparte, clave propia) — nunca sale del teléfono
```

## Decisiones ya tomadas que condicionan la arquitectura

- **Dos bases cifradas separadas** (`ayni.db` y «Mi familia»), cada una con su clave en el Keystore (`cifrado.dart:24-39`, `storageNamespace`). Borrar «Mi familia» no toca la caché comunitaria.
- **Idempotencia por `client_id`** en servidor y cliente (`init.sql:86,310`; `sync_engine.dart:73-76`).
- **Mesh deshabilitada por diseño** con interfaz preparada (`mesh_relay_engine.dart:133-155`).
- **Configuración solo por `--dart-define`** (`env.dart`), sin ficheros de entorno en el APK.

## Recomendación (sin reestructuración masiva)

1. No mover carpetas. El patrón por funcionalidad ya existe y las pruebas dependen de las rutas.
2. Trocear solo `familiar_form_screen.dart` (1055 l.) cuando se toque por otro motivo; no por estética.
3. Formalizar `core/sync` y `core/nearby` en `domain/` + `infrastructure/` únicamente si se añade un segundo transporte (p. ej. BLE directo); hoy no aporta.
4. Mantener la regla «la presentación no importa `supabase_flutter`»: corregir las 2 excepciones cuando se editen esos archivos.
