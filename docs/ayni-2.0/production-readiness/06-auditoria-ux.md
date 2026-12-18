# 06 · Auditoría UX y accesibilidad

Referencia: Rediseño v4 (`lib/shared/widgets/ayni_*.dart`, `lib/app/tokens.dart`, Figtree, SVG). Base: `notas-D-ux-accesibilidad.md` (auditoría anterior, HEAD `6886781`) actualizada con los commits P0 (`2a15337`…`5f4f2df`).

## 6.1 Estado tras el bloque P0

| Punto (§10 del encargo) | Estado | Evidencia |
|---|---|---|
| Texto 200 % | VERIFICADO (U): 28 casos en 320 y 360 dp sobre **todas** las rutas, sin filtrar desbordes ajenos; banda y pie desplazables (`5f4f2df`) | `letra_200_test.dart` 28/28 |
| 320 dp | VERIFICADO (U) | ídem |
| TalkBack | VERIFICADO PARCIALMENTE: Volver/Escuchar/resumen-cola con acción `tap` (`2a15337`, `semantica_acciones_test.dart`); textos de sistema en español (`flutter_localizations`, `c840895`). **TalkBack real en teléfono: PENDIENTE (F)** | tests |
| ≥ 48 dp | VERIFICADO PARCIALMENTE: `androidTapTargetGuideline` en 7 pantallas (`accesibilidad_test.dart:27-57`); faltan Nearby, Mi familia, cola | tests |
| Contraste | VERIFICADO PARCIALMENTE: 16 pares de tokens ≥ 4,5:1 calculados (`sistema_diseno_test.dart:26-57`); sin `textContrastGuideline` sobre pantallas reales | tests |
| Lectura en voz alta | VERIFICADO (U): botón Escuchar en todas las pantallas con `AyniPantalla`/`AyniShell`; **falta** en formulario y «reportar» de Mi familia | `ayni_encabezado.dart:86-90` |
| Navegación con teclado | PENDIENTE (P2): no probado; `go_router` + Material dan foco básico | — |
| Español sencillo | VERIFICADO (U): errores traducidos por `textoDeError` (`de42fd9`, `texto_error_test.dart`); `Locale('es','PE')` | tests |
| SOS prioritario | VERIFICADO (U): `encabezado-sos` visible en Inicio, Mapa, Publicar y Perfil (`649b6ee`, `sos_visible_test.dart`); alternativa sin mantener pulsado | tests |
| Estados vacíos / carga / error | VERIFICADO PARCIALMENTE: `AsyncValue` con `textoDeError`; estados vacíos existen en Servicios/Favores; sin revisión sistemática de cada lista | lectura |
| Indicador de conexión | VERIFICADO (U): modos normal / sin internet / emergencia en Inicio y barra de estado | `indicadores_estado_test.dart` |
| Modo offline comprensible | VERIFICADO (U): Inicio cambia según modo (`inicio_screen.dart:205-296`) | `pantallas_test.dart` |
| Acciones reversibles | VERIFICADO PARCIALMENTE: retirar alerta ✔, cancelar SOS ✔; eliminar familiar pide confirmación ✔; borrar publicación propia **no existe** (decisión de producto, no defecto) | lectura |
| Animaciones | discretas (sin paquetes de animación); `AyniProgreso` «Paso X de 3» | lectura |
| Pantallas saturadas | `familiar_form_screen.dart` (1055 l.) es la más densa; funciona a 200 % | U |
| Menores que usan la app | **PENDIENTE (P1):** sin control de edad ni aviso para tutores en onboarding | notas-D |
| Pruebas con usuarios representativos | **PENDIENTE (Fase E):** ninguna; se diseña guion en §6.3 | — |

## 6.2 Hallazgos nuevos de esta revisión

| ID | Prioridad | Hallazgo | Acción |
|---|---|---|---|
| UX-01 | P1 | Nearby no indica que requiere la app abierta y la pantalla encendida (ver 05 MOB-02) | texto en `control_nearby.dart` + widget test |
| UX-02 | P1 | Cerrar sesión no advierte de pendientes (ver 04 §4.3) | hoja de confirmación con conteo |
| UX-03 | P1 | Mi familia: formulario y «reportar» sin Escuchar | reutilizar `AyniEncabezado` con `escuchar:` |
| UX-04 | P1 | Consentimiento marcado `2026-11-borrador` (`onboarding_providers.dart:6`) y sin enlace a política | depende de 11 / P0-5 |
| UX-05 | P2 | `androidTapTargetGuideline` y `textContrastGuideline` en todas las rutas (como `letra_200_test`) | ampliar `accesibilidad_test.dart` |
| UX-06 | P2 | Navegación por teclado (Tab/Enter) en SOS y Publicar | widget test con `FocusTraversal` |
| UX-07 | P2 | Snackbars de 4 s para mensajes importantes: adultos mayores no alcanzan a leer | usar `AyniHoja` o duración 8 s en errores |

## 6.3 Guion para la beta cerrada (Fase E) — 5 recorridos

Participantes objetivo: 2 adultos mayores (≥ 65), 2 adultos sin experiencia con apps, 1 joven; teléfonos propios Android ≥ 8.

1. Instalar, pasar onboarding, encontrar el botón SOS sin ayuda. Medir: tiempo, ¿lo encontró?, ¿entendió «mantener 3 s»?
2. Publicar un favor con plantilla en ≤ 3 toques desde Publicar.
3. Con modo avión: crear SOS, leer el estado, decir con sus palabras qué pasó («¿ya llegó a alguien?»). Criterio: el usuario **no** cree que fue entregado.
4. Mi familia: registrar un familiar; explicar qué datos se compartirían al reportar. Criterio: entiende que las casillas vienen desmarcadas.
5. TalkBack activado (participante con baja visión si es posible): recorrer Inicio → SOS → Volver.

Registro: hoja por participante con tarea / éxito / tiempo / cita literal / problema observado. Consentimiento informado firmado; sin grabar pantalla con datos de terceros.
