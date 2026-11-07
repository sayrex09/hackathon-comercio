# Privacidad de ubicación/teléfono y mínimo privilegio (2026-11-07)

Estado: **VERIFICADO EN SUPABASE LOCAL**. No aplicado a ninguna base remota
(no hay proyecto vinculado: no existe `supabase/.temp/project-ref`).

## Hallazgos (reproducidos antes de corregir)

| ID | Severidad | Hallazgo | Cómo se reprodujo |
|----|-----------|----------|-------------------|
| S1 | Crítica | Cualquier sesión, incluso anónima, podía hacer `PATCH perfiles {rol:'moderador', verificado:true}` y luego declarar emergencias | Probe REST con sesión anónima: HTTP 200 y rol cambiado |
| S2 | Alta | La clave anon leía por REST la ubicación **exacta** de pedidos y SOS, `contacto`, `avales.ubicacion_aval`, y `perfiles.telefono`/`ubicacion` | Probe REST anon devolvía las columnas |
| S3 | Alta | El "jitter" dependía solo de `md5(id)` (id público), así que era reversible. Distancia y radio se calculaban sobre el punto exacto (trilateración) | Lectura del SQL |
| S4 | Media | Realtime emitía la fila completa (ubicación y contacto) | `realtime_probe.cjs` |

## Corrección

- Migración: `supabase/migrations/20261107190000_privacidad_y_permisos.sql`.
- Rollback sin reset: `supabase/rollback/20261107190000_privacidad_y_permisos.down.sql`.

Qué hace la migración:

1. **Esquema `privado`** (no expuesto por la API), con una sal secreta para el enmascarado y las funciones `punto_publico` y `tipo_publico`.
2. **Privilegios mínimos por tabla y columna:**
   - anon no lee tablas base;
   - authenticated no lee `ubicacion`, `contacto`, `telefono` ni `ubicacion_aval`;
   - en `perfiles` solo se puede editar `nombre`, `avatar_url` y `telefono` (`rol` y `verificado` ya no se pueden editar).
3. **`mi_perfil()`**: el perfil propio, con teléfono, se lee solo por RPC.
4. **`publicaciones_cercanas`**:
   - mantiene la misma firma;
   - los no autorizados reciben un punto aproximado (50–150 m, determinístico, con sal secreta);
   - la distancia y el filtro se calculan sobre ese punto.

   Están autorizados el autor, los moderadores, quien ya respondió y los tipos públicos por naturaleza (servicio, recomendación, ofrezco favor, recurso de emergencia).

   > **Actualizado por `20261108010000_ubicacion_aproximada_y_orden_distancia.sql` (RNF-10).** «Autorizado» ahora solo decide el **contacto**. La **ubicación exacta** queda para el autor, los moderadores, quien respondió «ofrezco ayuda» o «voy en camino» y los recursos de emergencia. Servicios, recomendaciones y «ofrezco favor» de terceros conservan el teléfono (RF-06), pero llegan con el punto aproximado. El orden pasa a ser por distancia en franjas de 100 m y, dentro de cada franja, por avales (RF-05). Se verifica con `supabase/tests/ubicacion_aproximada.test.sql`; el rollback está en `supabase/rollback/`.
5. **`publicar`** pasa a `security definer`:
   - sigue fijando `autor_id = auth.uid()`, lo que equivale a la policy INSERT original;
   - el upsert sobre una publicación ajena sigue bloqueado (`where autor_id = v_uid`);
   - ya no guarda la "última ubicación" del vecino en `perfiles`.
6. **`avalar`**:
   - la regla de < 3 km se mide contra el punto que el vecino puede ver (evita trilaterar);
   - ya no guarda la ubicación en el perfil.

**Cambio en la PWA** (sin cambio de interfaz): en `src/components/app-provider.tsx`, el perfil propio se lee con `rpc("mi_perfil")`. Si la RPC no existe, cae al select directo. Así funciona **con y sin** la migración.

> Orden de despliegue obligatorio: **primero el código y después la migración.** El código anterior de `main` hace `select telefono from perfiles`, que la migración deniega: el perfil, el rol de moderador y la verificación no cargarían.

## Evidencia (2026-11-07, Supabase local)

| Prueba | Resultado |
|--------|-----------|
| `npx supabase test db` (pgTAP, `supabase/tests/privacidad_permisos.test.sql`) | **57/57 PASS** |
| `supabase/tests/dry_run.sh` (migración y pruebas en una transacción con ROLLBACK) | 57/57 |
| Corrida de control: pgTAP con la migración revertida (down.sql en transacción) | 7 ok y 18 not ok (4, 6–12, 15–24); luego aborta al no existir `mi_perfil()`. **Las pruebas detectan el fallo sin la corrección.** |
| Rollback: diff de grants y funciones (`prosecdef`, `md5(prosrc)`, EXECUTE) antes/después de migración + down | **Idéntico** |
| Probe REST anon (perfiles, publicaciones, avales) | `42501 permission denied` en las tres |
| Probe de escalada S1 (PATCH rol/verificado) | **HTTP 403**, el rol sigue `vecino` |
| `realtime_probe.cjs` (anon, INSERT/UPDATE/DELETE) | Payload sin `ubicacion` ni `contacto` (3 eventos) |
| `tsc --noEmit` / `npm run lint` / `npm run build` | OK / 0 errores (8 warnings previos) / OK |

### E2E en navegador (`next start` en :3001, 3 sesiones anónimas distintas)

| Flujo | Resultado |
|-------|-----------|
| Feed y `/mapa` como anon | Cargan; el mapa muestra 20 publicaciones |
| Contacto de un **servicio** como anon | wa.me/tel visibles (público por naturaleza) ✓ |
| A publica "Pido un favor" con WhatsApp | Guardado; `perfiles.ubicacion` del autor queda NULL ✓ |
| B abre el pedido sin responder | Sin enlace de WhatsApp; "ubicación aproximada" ✓ |
| B pulsa "Puedo ayudar" | Aparece "Contactar por WhatsApp" ✓ |
| B publica **sin conexión** (CDP offline) y reconecta | Toast "guardado"; la fila llega a la base y el outbox queda en 0 ✓ |
| Moderador declara una emergencia desde `/admin` | El rol se lee vía `mi_perfil` y la declaración funciona ✓ |
| A envía un SOS (`emergencia_reporte`) | Visible en la lista de emergencia de B ✓ |
| B abre el SOS | Sin contacto hasta "Voy en camino"; después aparece ✓ |
| El moderador ve el contacto del SOS | ✓ |
| El moderador cierra la emergencia | La emergencia queda inactiva y el SOS `cerrada` ✓ |
| Usuario verificado avala un servicio | De 3 a 4 avales ✓ |
| `/perfil`: guardar el teléfono y recargar | Se conserva (vía `mi_perfil`) ✓ |

Los datos de prueba (`PRUEBA-SEC*` y los usuarios anónimos de prueba) se borraron al terminar.

## No verificado / pendiente

- **Base remota:** no hay proyecto vinculado y no se aplicó nada en remoto. Para aplicarla:
  1. desplegar primero el front con este `app-provider`;
  2. después, `supabase db push`;
  3. luego, re-ejecutar los probes contra el remoto.
- El requisito de "cuenta verificada para publicar" es solo de interfaz (antes y después). No es una regresión, pero sigue pendiente moverlo al servidor si se quiere exigir.
- El enmascarado (50–150 m) protege frente a trilateración desde la API, pero no frente a quien ya está autorizado (respondió). Esto es intencional.
