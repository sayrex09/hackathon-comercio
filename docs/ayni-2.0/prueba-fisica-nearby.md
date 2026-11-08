# Prueba física Nearby v1 — registro

Estado: **NO EJECUTADA.** A fecha de creación (2026-11-08) `adb devices` solo muestra `emulator-5554`. El emulador no tiene radio Nearby real, así que no cuenta para esta prueba.

Casos y criterio de aprobación: `diagnostico-nearby-mesh.md` §3.

Hasta que esta tabla tenga resultados reales, Nearby v1 se considera **implementado y probado en host (simulado)**, no verificado en teléfonos.

## Preparación

```bash
cd ayni_app
tool/prueba_fisica_nearby.sh dispositivos           # deben salir 2 físicos
tool/prueba_fisica_nearby.sh instalar env/network.json
tool/prueba_fisica_nearby.sh logs                   # dejar corriendo en otra terminal
```

- En ambos teléfonos: modo avión, con **Bluetooth y Wi-Fi encendidos** y la ubicación activada.
- `instalar` usa `install -r`: no borra la base cifrada.
- Las evidencias se guardan en `ayni_app/build/prueba_fisica/` (logcat por teléfono, F9.txt y F10.txt).
- Build probado: escribir aquí el commit (`git rev-parse --short HEAD`).

## Dispositivos

| Rol | Serial | Modelo | Android / API | ABI |
|---|---|---|---|---|
| A | | | | |
| B | | | | |

## Resultados

Marcar ✅, ❌ o ⚠️. Anotar la hora y el tiempo medido y, si falla, la línea del logcat.

| # | Caso | A→B | B→A | Tiempo | Notas / evidencia |
|---|---|---|---|---|---|
| F1 | Primer arranque sin red | | | | |
| F2 | Activar Nearby; se ven en ≤ 30 s | | | | |
| F3 | Mismo código en ambos; aceptar → `listo` | | | | |
| F4 | SOS llega y el emisor pasa a «confirmado» | | | | |
| F5 | 1 m / 10 m / 30 m / tras una pared | | | | |
| F6 | Pantalla apagada / segundo plano / app cerrada | | | | |
| F7 | Alejarse y volver: reconexión y reenvío sin duplicados | | | | |
| F8 | Reenviar el mismo SOS: no se duplica | | | | |
| F9 | 30 min activo: batería al inicio y al final | | | | |
| F10 | `files/ayni.db` cifrada en el teléfono | | | | |

**Recordatorio:** «confirmado» solo significa que la app del teléfono vecino validó y guardó el SOS. No equivale a una entrega a servicios de emergencia ni a un destinatario final.

## Fallos encontrados y correcciones

| Caso | Síntoma (log) | Causa | Corrección (commit + prueba) | Re-verificado en físico |
|---|---|---|---|---|
| | | | | |
