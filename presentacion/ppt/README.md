# Presentaciones (PPT) de Ayni 2.0

En esta carpeta hay dos versiones del pitch, ambas de 15 diapositivas y generadas con python-pptx.

## Versión principal: pitch estratégico para pilotos

Narrativa comercial, en este orden obligatorio:
1. Servicios vecinales.
2. Emergencias.
3. Familia y reconocimiento facial (este último, como investigación).
4. Sonar (investigación).
5. Tecnología de comunicación.
6. Impacto y propuesta.

| Archivo | Qué es |
|---|---|
| `AYNI_2_0_Pitch_Estrategico.pptx` | Presentación editable (textos, formas, tabla y gráfico de pruebas editable), con notas del expositor en cada diapositiva |
| `AYNI_2_0_Pitch_Estrategico.pdf` | Exportación con Figtree incrustada |
| `AYNI_2_0_Guion_Expositor.md` | Recorrido con tiempos, simulación de tres evaluadores con sus objeciones y respuestas cortas |
| `AYNI_2_0_Evidencias.md` | Pruebas del commit `6886781`, clasificación de funciones en 5 niveles, fuentes de cada cifra y origen de cada captura |
| `generar_pitch_estrategico.py` | Script reproducible: genera el PPTX y, salvo con `--solo-pptx`, el PDF y los PNG de revisión en `render/estrategico-*.png` |

## Versión anterior: pitch centrado en emergencias

Incluida en el commit `9692be1`. Usa cifras de pruebas del commit `9931e7b`.

- `Ayni-2.0-pitch.pptx` y `Ayni-2.0-pitch.pdf`.
- `GUION-EXPOSITOR.md` y `EVIDENCIAS-Y-FUENTES.md`.
- `generar_presentacion.py`.

## Capturas

`capturas/` contiene capturas reales del emulador, ya revisadas, con los datos de demostración de `supabase/seed.sql`. Los nombres de cuentas reales se reemplazaron por ficticios.

No se versionan:
- `render/`
- `.build/`
- `.venv/`

## Regenerar

```bash
cd presentacion/ppt
python3 -m venv .venv && .venv/bin/pip install python-pptx pillow
# Figtree debe estar instalada para que el PDF salga con la tipografía correcta:
mkdir -p ~/.local/share/fonts/figtree && cp ../../ayni_app/assets/fonts/Figtree-*.ttf ~/.local/share/fonts/figtree/ && fc-cache -f
.venv/bin/python generar_pitch_estrategico.py     # requiere soffice y pdftoppm
```

## Reglas

- **Cifras:** solo las que estén en `AYNI_2_0_Evidencias.md`. Si cambia el código:
  1. Vuelve a ejecutar las pruebas.
  2. Actualiza la constante `COMMIT`, la diapositiva 13 y ese documento.
- **Capturas:** no pueden mostrar nombres, teléfonos ni direcciones reales, ni nada de `ayni_app/env/`.
- **Contacto:** antes de presentar, agrega el contacto del equipo en la diapositiva 15.
