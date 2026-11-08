# Presentación (PPT) de Ayni 2.0

Pitch de 15 diapositivas: problema → consecuencias → oportunidad → solución → demo → diferenciación → evidencias → impacto → hoja de ruta → propuesta.

## Archivos

| Archivo | Qué es |
|---|---|
| `Ayni-2.0-pitch.pptx` | Presentación editable: textos, formas y gráficos de barras, con notas del expositor en cada diapositiva |
| `Ayni-2.0-pitch.pdf` | Exportación con Figtree incrustada, para proyectar o enviar |
| `GUION-EXPOSITOR.md` | Estrategias A/B/C, guion con tiempos (~6 min) y respuestas a preguntas probables |
| `EVIDENCIAS-Y-FUENTES.md` | Origen de cada cifra y afirmación: pruebas, código, fuentes oficiales y capturas; incluye lo que no se verificó |
| `generar_presentacion.py` | Script reproducible que genera el PPTX y, con `--pdf`, el PDF y los PNG de revisión |
| `capturas/` | Capturas reales del emulador, ya revisadas; los nombres personales se reemplazaron por ficticios |

No se versionan `render/` (PNG de revisión), `.build/` (capturas con esquinas redondeadas) ni `.venv/`.

## Regenerar

```bash
cd presentacion/ppt
python3 -m venv .venv && .venv/bin/pip install python-pptx pillow
# Figtree debe estar instalada para que el PDF salga con la tipografía correcta:
mkdir -p ~/.local/share/fonts/figtree && cp ../../ayni_app/assets/fonts/Figtree-*.ttf ~/.local/share/fonts/figtree/ && fc-cache -f
.venv/bin/python generar_presentacion.py --pdf   # requiere soffice y pdftoppm
```

## Reglas

- No pongas cifras que no estén en `EVIDENCIAS-Y-FUENTES.md`. Si cambian las pruebas, vuelve a ejecutarlas y actualiza ese documento y las diapositivas 11 y 12.
- Las capturas no pueden mostrar nombres, teléfonos ni direcciones reales, ni nada de `ayni_app/env/`.
- Antes de presentar, reemplaza `[Equipo · correo · teléfono de contacto]` en la diapositiva 15.
