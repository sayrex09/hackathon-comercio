#!/usr/bin/env python3
"""Genera la presentación de Ayni 2.0 (PPTX editable) de forma reproducible.

Uso (desde presentacion/ppt/):
    python3 -m venv .venv && .venv/bin/pip install python-pptx pillow
    .venv/bin/python generar_presentacion.py            # crea Ayni-2.0-pitch.pptx
    .venv/bin/python generar_presentacion.py --pdf      # además exporta PDF y PNG

Requisitos para --pdf: LibreOffice (soffice) y poppler (pdftoppm).
La tipografía es Figtree (ayni_app/assets/fonts). Instálala en el sistema
antes de exportar; si falta, LibreOffice y PowerPoint la sustituyen.

Todas las cifras externas tienen fuente en la diapositiva y en
EVIDENCIAS-Y-FUENTES.md. Las cifras de pruebas salen de las ejecuciones
registradas en ese documento (commit 9931e7b, 8 nov 2026).
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.util import Emu, Inches, Pt
from lxml import etree

AQUI = Path(__file__).resolve().parent
CAPTURAS = AQUI / "capturas"
BUILD = AQUI / ".build"
LOGO = AQUI.parent.parent / "ayni_app" / "assets" / "images" / "ayni_simbolo.png"
SALIDA = AQUI / "Ayni-2.0-pitch.pptx"

# ---------------------------------------------------------------- sistema visual
VERDE = RGBColor(0x0D, 0x6B, 0x5E)
VERDE_OSC = RGBColor(0x08, 0x4A, 0x41)
VERDE_CLARO = RGBColor(0xE3, 0xEF, 0xEC)
ROJO = RGBColor(0xC6, 0x2F, 0x1B)
ROJO_CLARO = RGBColor(0xF8, 0xE4, 0xE0)
FONDO = RGBColor(0xFA, 0xF7, 0xF2)
ARENA = RGBColor(0xF0, 0xEC, 0xE4)
LINEA = RGBColor(0xDD, 0xD6, 0xCA)
TINTA = RGBColor(0x1A, 0x24, 0x21)
TEXTO_SEC = RGBColor(0x56, 0x62, 0x5D)
BLANCO = RGBColor(0xFF, 0xFF, 0xFF)
AMBAR = RGBColor(0x9A, 0x5B, 0x00)
AMBAR_CLARO = RGBColor(0xF6, 0xEB, 0xD7)
GRIS_CLARO = RGBColor(0xEC, 0xEA, 0xE6)

F_REG = "Figtree"
F_SEMI = "Figtree SemiBold"
F_XB = "Figtree ExtraBold"

W, H = 13.333, 7.5
M = 0.7  # margen lateral


# ---------------------------------------------------------------- utilidades
def rgb_hex(c: RGBColor) -> str:
    return str(c)


def texto(slide, x, y, w, h, contenido, *, size: float = 18, font=F_REG, color=TINTA,
          bold=False, align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP,
          spacing=1.08, after=0, nombre=None):
    """Caja de texto. `contenido` = str o lista de párrafos.

    Un párrafo puede ser str o lista de runs (texto, {opciones}).
    """
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    if nombre:
        tb.name = nombre
    tf = tb.text_frame
    tf.word_wrap = True
    tf.auto_size = None
    tf.margin_left = tf.margin_right = 0
    tf.margin_top = tf.margin_bottom = 0
    tf.vertical_anchor = anchor
    parrafos = contenido if isinstance(contenido, list) else [contenido]
    for i, par in enumerate(parrafos):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = align
        p.line_spacing = spacing
        p.space_after = Pt(after)
        runs = par if isinstance(par, list) else [(par, {})]
        for t, op in runs:
            r = p.add_run()
            r.text = t
            f = r.font
            f.name = op.get("font", font)
            f.size = Pt(op.get("size", size))
            f.bold = op.get("bold", bold)
            f.italic = op.get("italic", False)
            f.color.rgb = op.get("color", color)
    return tb


def rect(slide, x, y, w, h, fill, *, forma=MSO_SHAPE.RECTANGLE, linea=None,
         radio=None, nombre=None):
    s = slide.shapes.add_shape(forma, Inches(x), Inches(y), Inches(w), Inches(h))
    if nombre:
        s.name = nombre
    if fill is None:
        s.fill.background()
    else:
        s.fill.solid()
        s.fill.fore_color.rgb = fill
    if linea is None:
        s.line.fill.background()
    else:
        s.line.color.rgb = linea[0]
        s.line.width = Pt(linea[1])
    _sin_estilo(s)
    if radio is not None and forma == MSO_SHAPE.ROUNDED_RECTANGLE:
        s.adjustments[0] = radio
    if s.has_text_frame:
        s.text_frame.margin_left = s.text_frame.margin_right = 0
    return s


def linea(slide, x1, y1, x2, y2, color=LINEA, ancho=1.0):
    c = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Inches(x1), Inches(y1),
                                   Inches(x2), Inches(y2))
    c.line.color.rgb = color
    c.line.width = Pt(ancho)
    _sin_estilo(c)
    return c


def _sin_estilo(shape):
    """Quita <p:style>: evita sombras/contornos del tema (LibreOffice los pinta)."""
    st = shape._element.find(qn("p:style"))
    if st is not None:
        shape._element.remove(st)


def lista(slide, x, y, w, h, items, *, size: float = 15, color_punto=VERDE, color=TINTA,
          despues=10, spacing=1.08):
    """Lista con viñetas reales (sangría francesa), un solo cuadro editable."""
    tb = texto(slide, x, y, w, h, items, size=size, color=color, spacing=spacing,
               after=despues)
    for p in tb.text_frame.paragraphs:
        pPr = p._p.get_or_add_pPr()
        pPr.set("marL", str(Inches(0.27)))
        pPr.set("indent", str(-Inches(0.27)))
        clr = etree.SubElement(pPr, qn("a:buClr"))
        etree.SubElement(clr, qn("a:srgbClr")).set("val", str(color_punto))
        etree.SubElement(pPr, qn("a:buSzPct")).set("val", "125000")
        etree.SubElement(pPr, qn("a:buFont")).set("typeface", F_REG)
        etree.SubElement(pPr, qn("a:buChar")).set("char", "•")
    return tb


def pastilla(slide, x, y, etiqueta, fill, color, *, size=12, alto=0.34, ancho=None):
    ancho = ancho or (0.22 + 0.105 * len(etiqueta) * size / 12)
    s = rect(slide, x, y, ancho, alto, fill, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.5)
    tf = s.text_frame
    tf.margin_top = tf.margin_bottom = 0
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf.paragraphs[0]
    p.alignment = PP_ALIGN.CENTER
    r = p.add_run()
    r.text = etiqueta
    r.font.name = F_SEMI
    r.font.size = Pt(size)
    r.font.color.rgb = color
    return s


def redondear(nombre: str) -> Path:
    """Copia la captura con esquinas redondeadas (para el mockup)."""
    BUILD.mkdir(exist_ok=True)
    out = BUILD / nombre
    im = Image.open(CAPTURAS / nombre).convert("RGBA")
    r = int(im.width * 0.075)
    mask = Image.new("L", im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, im.width - 1, im.height - 1), r, fill=255)
    im.putalpha(mask)
    im.save(out)
    return out


def telefono(slide, nombre, x, y, alto, *, sombra=True, color_sombra=LINEA):
    """Mockup de teléfono editable: marco + captura real."""
    ratio = 672 / 1496
    borde = alto * 0.022
    ancho = (alto - 2 * borde) * ratio + 2 * borde
    if sombra:
        rect(slide, x + 0.06, y + 0.1, ancho, alto, color_sombra,
             forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.11, nombre="sombra")
    rect(slide, x, y, ancho, alto, TINTA, forma=MSO_SHAPE.ROUNDED_RECTANGLE,
         radio=0.11, nombre="marco")
    slide.shapes.add_picture(str(redondear(nombre)), Inches(x + borde), Inches(y + borde),
                             height=Inches(alto - 2 * borde))
    return ancho


def fondo(slide, color=FONDO):
    bg = slide.background.fill
    bg.solid()
    bg.fore_color.rgb = color


def pie(slide, n, fuente=None, *, oscuro=False):
    col = RGBColor(0xC9, 0xD3, 0xCF) if oscuro else TEXTO_SEC
    if fuente:
        texto(slide, M, H - 0.52, W - 2 * M - 1.4, 0.4, fuente, size=10.5, color=col,
              spacing=1.0, anchor=MSO_ANCHOR.BOTTOM, nombre="fuente")
    texto(slide, W - M - 1.2, H - 0.45, 1.2, 0.3,
          [[("AYNI  ", {"font": F_XB, "color": BLANCO if oscuro else VERDE}),
            (f"{n:02d}", {"color": col})]],
          size=11, align=PP_ALIGN.RIGHT, nombre="numero")


def kicker(slide, x, y, t, color=VERDE):
    texto(slide, x, y, 8, 0.3, t.upper(), size=13, font=F_SEMI, color=color)


def titulo(slide, t, *, y=0.95, w=None, size=36, color=TINTA, x=M):
    return texto(slide, x, y, w or (W - 2 * M), 1.4, t, size=size, font=F_XB,
                 color=color, spacing=1.0)


def notas(slide, t):
    slide.notes_slide.notes_text_frame.text = t


# ---------------------------------------------------------------- diapositivas
def s01_portada(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    rect(s, 8.25, 0, W - 8.25, H, VERDE, nombre="panel")
    if LOGO.exists():
        s.shapes.add_picture(str(LOGO), Inches(M), Inches(0.75), height=Inches(0.62))
    texto(s, M + 0.78, 0.83, 4, 0.5, "Ayni", size=26, font=F_XB, color=VERDE)
    texto(s, M, 2.05, 7.2, 2.6,
          "Cuando la señal se cae, el barrio sigue conectado.",
          size=50, font=F_XB, spacing=0.98)
    texto(s, M, 4.75, 6.9, 1.0,
          "Una app Android para pedir y ofrecer ayuda entre vecinos, "
          "con internet o sin él.", size=21, color=TEXTO_SEC, spacing=1.15)
    pastilla(s, M, 5.95, "Prototipo funcional", VERDE_CLARO, VERDE, size=13, ancho=2.25)
    pastilla(s, M + 2.4, 5.95, "Propuesta de piloto municipal", ARENA, TINTA, size=13,
             ancho=3.35)
    texto(s, M, H - 0.75, 7, 0.3, "Ayni 2.0 · noviembre de 2026", size=12, color=TEXTO_SEC)
    telefono(s, "inicio-sin-internet.png", 9.15, 0.55, 6.4, color_sombra=VERDE_OSC)
    notas(s, "Abrir sin presentarse todavía. Una frase: «Cuando la señal se cae, "
             "el barrio sigue conectado». Pausa. Luego: «Les vamos a mostrar por qué "
             "importa, qué ya funciona y qué les pedimos». La pantalla es real: "
             "el emulador está en modo avión (banda «Sin internet»).")


def s02_problema(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s, TINTA)
    kicker(s, M, 0.8, "15 de agosto de 2007 · Pisco, Ica", RGBColor(0xF2, 0x9E, 0x8F))
    texto(s, M, 1.35, 6, 2.6, "596", size=170, font=F_XB, color=BLANCO, spacing=0.9)
    texto(s, M, 3.85, 5.6, 1.2,
          "personas fallecidas en el sismo de magnitud 7,9 que golpeó Ica.",
          size=22, color=RGBColor(0xDD, 0xE4, 0xE1), spacing=1.15)
    rect(s, 7.05, 1.45, 0.07, 3.0, ROJO, nombre="filete")
    texto(s, 7.45, 1.35, 5.2, 3.2,
          "«…los servicios de agua, luz, teléfono e Internet colapsaron "
          "totalmente en Pisco.»", size=30, font=F_SEMI, color=BLANCO, spacing=1.12)
    texto(s, 7.45, 4.25, 5.0, 0.6, "Compendio Estadístico de INDECI sobre 2007",
          size=14, color=RGBColor(0xC9, 0xD3, 0xCF))
    texto(s, M, 5.6, 11.5, 0.8,
          "La próxima vez, el teléfono seguirá en el bolsillo. La pregunta es si servirá "
          "para algo cuando no haya red.", size=20, font=F_SEMI,
          color=RGBColor(0xF2, 0x9E, 0x8F))
    pie(s, 2, "Fuentes: INDECI, Compendio Estadístico de Prevención y Atención de Desastres "
              "2007 (cap. sismo del 15 de agosto). IGP, «El sismo de Pisco del 15 de agosto, "
              "2007 (7.9Mw)», informe preliminar.", oscuro=True)
    notas(s, "Empezar por un hecho, no por la app. 596 fallecidos (INDECI). Leer la cita "
             "despacio: agua, luz, teléfono e internet colapsaron. No dramatizar más: el "
             "dato basta. Cerrar con la pregunta de la diapositiva.")


def s03_consecuencias(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Consecuencias")
    titulo(s, "En una emergencia, lo primero que se satura es la comunicación.",
           w=8.8, y=1.15)
    # dato duro
    texto(s, M, 2.85, 3.4, 1.4, "30 %", size=88, font=F_XB, color=ROJO, spacing=0.9)
    texto(s, M, 4.15, 3.6, 1.2,
          "de la planta externa de telefonía fija colapsó en la zona del desastre "
          "(Pisco, 2007).", size=16, color=TEXTO_SEC, spacing=1.15)
    linea(s, 4.75, 2.95, 4.75, 5.35)
    texto(s, 5.15, 2.9, 7.4, 1.6,
          "«…cuando los canales tradicionales, como llamadas o mensajes de texto, "
          "se ven saturados o interrumpidos…»", size=22, font=F_SEMI, spacing=1.15)
    texto(s, 5.15, 4.35, 7.4, 0.9,
          "Así explica el MTC por qué existe la Línea 119: el propio Estado "
          "reconoce que las vías normales fallan cuando más se necesitan.",
          size=16, color=TEXTO_SEC, spacing=1.15)
    # lo que pasa en el barrio
    y = 5.75
    rect(s, M, y - 0.12, W - 2 * M, 0.02, LINEA)
    for i, t in enumerate(["Familias que no saben de los suyos.",
                           "Vecinos que podrían ayudar, pero no saben quién lo necesita.",
                           "Pedidos de auxilio que dependen de una señal que no hay."]):
        x = M + i * 4.0
        rect(s, x, y + 0.08, 0.12, 0.12, ROJO, forma=MSO_SHAPE.OVAL)
        texto(s, x + 0.25, y, 3.6, 0.7, t, size=15, font=F_SEMI, spacing=1.1)
    pie(s, 3, "Fuentes: INDECI, Compendio Estadístico 2007, sección «Colapso de "
              "comunicaciones» (con base en OSIPTEL, Res. 123-2007-PD-OSIPTEL). MTC, nota "
              "«MTC recuerda a la ciudadanía el uso de la Línea 119…», gob.pe.")
    notas(s, "El problema no es solo el sismo: es quedarse incomunicado. El 30 % viene "
             "de INDECI citando a OSIPTEL. La cita del MTC es actual: el Estado ya asume "
             "que llamadas y SMS se saturan; por eso creó el 119. Las tres consecuencias "
             "de abajo son la traducción humana, no cifras.")


def s04_oportunidad(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Oportunidad")
    titulo(s, ["El celular ya está en casa.", "El internet, no siempre."], w=11, y=1.15,
           size=34)
    # barras (formas editables, escala 0–100 %)
    x0, ancho_max, y0 = M, 6.6, 2.75
    datos = [("Hogares con telefonía móvil", 95.9, VERDE),
             ("Hogares con internet", 64.5, RGBColor(0x9B, 0xB8, 0xB1))]
    for i, (etq, v, col) in enumerate(datos):
        y = y0 + i * 1.45
        texto(s, x0, y, 6.5, 0.4, etq, size=17, font=F_SEMI)
        rect(s, x0, y + 0.45, ancho_max, 0.5, GRIS_CLARO, nombre="riel")
        rect(s, x0, y + 0.45, ancho_max * v / 100, 0.5, col, nombre=f"barra {v}")
        texto(s, x0 + ancho_max + 0.2, y + 0.33, 1.6, 0.7,
              f"{v:.1f}".replace(".", ",") + " %", size=30, font=F_XB,
              color=VERDE if i == 0 else TEXTO_SEC)
    texto(s, x0, 5.6, 7.5, 0.4, "Perú, II trimestre de 2026 · INEI",
          size=13, color=TEXTO_SEC)
    # quién más lo necesita
    xr = 9.35
    rect(s, xr - 0.35, 2.7, 0.02, 3.2, LINEA)
    texto(s, xr, 2.7, 3.4, 0.4, "Y quien más lo necesita:", size=16, font=F_SEMI,
          color=TEXTO_SEC)
    texto(s, xr, 3.15, 3.4, 0.8, "14,3 %", size=44, font=F_XB, color=ROJO)
    texto(s, xr, 3.95, 3.3, 0.6, "de la población tiene 60 años o más (2026).",
          size=15, spacing=1.1)
    texto(s, xr, 4.6, 3.4, 0.8, "10,3 %", size=44, font=F_XB, color=ROJO)
    texto(s, xr, 5.4, 3.3, 0.6, "declaró alguna discapacidad (Censos 2017).",
          size=15, spacing=1.1)
    pie(s, 4, "Fuentes: INEI, «Las Tecnologías de Información y Comunicación en los Hogares: "
              "II Trimestre 2026». INEI, «Situación de la Población Adulta Mayor: I Trimestre "
              "2026». INEI, «Perfil Sociodemográfico de la Población con Discapacidad, 2017».")
    notas(s, "Aquí cambia el tono: hay una oportunidad. Casi todos los hogares tienen "
             "celular (95,9 %), pero un tercio no tiene internet (64,5 % sí). Una solución "
             "tiene que funcionar con el celular que ya existe, aun sin datos. Y tiene que "
             "servir a adultos mayores y personas con discapacidad: por eso la "
             "accesibilidad no es un extra.")


def s05_solucion(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Solución")
    titulo(s, "Ayni: una app de barrio que sigue funcionando cuando falla la red.",
           w=7.4, y=1.15, size=34)
    filas = [
        (VERDE, "Con internet", "Pides o ofreces favores y servicios, ves el mapa del "
                                "barrio y quién necesita ayuda cerca."),
        (TEXTO_SEC, "Sin internet", "Todo se guarda en el teléfono y se envía solo cuando "
                                    "vuelve la señal."),
        (ROJO, "En emergencia", "Un SOS en 3 segundos, con caminos de respaldo: SMS, "
                                "código QR y red cercana."),
    ]
    y = 2.95
    linea(s, M + 0.14, y + 0.2, M + 0.14, y + 2.75, LINEA, 2)
    for col, t, d in filas:
        rect(s, M, y + 0.06, 0.28, 0.28, col, forma=MSO_SHAPE.OVAL)
        texto(s, M + 0.55, y, 6.3, 0.45, t, size=21, font=F_XB, color=col)
        texto(s, M + 0.55, y + 0.45, 6.1, 0.8, d, size=16, color=TINTA, spacing=1.12)
        y += 1.3
    telefono(s, "inicio-sin-internet.png", 8.6, 0.6, 6.1)
    pie(s, 5, "«Ayni»: reciprocidad andina, ayuda que se devuelve. Capturas: emulador "
              "Android, build del 8 nov 2026. El nombre de la cuenta se reemplazó por uno ficticio.")
    notas(s, "Explicar la app en tres estados, no en funciones. La app detecta el modo "
             "y cambia la pantalla de inicio. En la captura se ve la banda «Sin internet» "
             "y el aviso de que lo publicado se enviará solo. Ayni = hoy por ti, mañana "
             "por mí.")


def s06_demo(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.7, "Demostración · SOS sin señal", ROJO)
    titulo(s, "Un SOS sin internet, en cuatro pasos.", y=1.05, size=34)
    pasos = [("sos-mantener.png", "1", "Mantén 3 s", "Evita activaciones accidentales."),
             ("sos-que-pasa.png", "2", "¿Qué pasa?", "Cinco opciones, sin escribir."),
             ("sos-cancelable.png", "3", "5 s para cancelar", "Si fue un error, se detiene."),
             ("sos-guardado.png", "4", "Queda guardado", "Y muestra otras vías de envío.")]
    alto, paso_x = 4.1, 3.05
    for i, (img, n, t, d) in enumerate(pasos):
        x = M + 0.15 + i * paso_x
        telefono(s, img, x, 2.0, alto, sombra=False)
        rect(s, x - 0.12, 6.27, 0.42, 0.42, ROJO, forma=MSO_SHAPE.OVAL)
        texto(s, x - 0.12, 6.27, 0.42, 0.42, n, size=15, font=F_XB, color=BLANCO,
              align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
        texto(s, x + 0.42, 6.2, 2.5, 0.35, t, size=16, font=F_XB)
        texto(s, x + 0.42, 6.55, 2.55, 0.35, d, size=12.5, color=TEXTO_SEC)
    notas(s, "DEMO. Si hay tiempo y equipo, mostrarlo en vivo en modo avión; si no, estas "
             "capturas son del emulador en modo avión. Paso 1: mantener 3 s (constante "
             "segundosPulsacionSos). Paso 2: elegir qué pasa. Paso 3: 5 s para cancelar. "
             "Paso 4: el SOS queda guardado y la app ofrece otros caminos. Decir claro: "
             "sin internet NO llega a nadie por sí solo; por eso existen los respaldos.")


def s07_canales(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Demostración · canales de respaldo", ROJO)
    titulo(s, "Si no hay internet, el pedido busca otro camino.", w=7.4, y=1.15)
    canales = [
        ("Internet", "Se envía solo cuando vuelve la señal. Sin duplicados.",
         "Probado con Supabase local", VERDE_CLARO, VERDE),
        ("SMS a «Mi familia»", "Mensaje ya escrito con la ubicación. La persona "
                               "confirma el envío.", "Probado en emulador",
         VERDE_CLARO, VERDE),
        ("Código QR", "Otro teléfono lo lee con la cámara: qué pasa, dónde, y los "
                      "números 105, 116 y 106.", "Probado", VERDE_CLARO, VERDE),
        ("Red cercana", "Teléfono a teléfono por Bluetooth y Wi-Fi, con "
                        "consentimiento.", "Beta · sin prueba física",
         AMBAR_CLARO, AMBAR),
    ]
    y = 2.7
    for t, d, estado, fcol, tcol in canales:
        texto(s, M, y, 2.6, 0.4, t, size=18, font=F_XB)
        pastilla(s, M, y + 0.45, estado, fcol, tcol, size=11, alto=0.3,
                 ancho=0.3 + 0.083 * len(estado))
        texto(s, M + 2.75, y + 0.02, 4.4, 0.8, d, size=14.5, color=TINTA, spacing=1.1)
        y += 1.0
        linea(s, M, y - 0.14, M + 7.15, y - 0.14)
    telefono(s, "sos-guardado.png", 8.45, 1.0, 5.4)
    telefono(s, "sos-qr.png", 10.75, 1.55, 4.85)
    pie(s, 7, "Capturas reales en modo avión. El QR contiene la ubicación aproximada simulada "
              "del emulador. «Red cercana» = Google Nearby Connections; estado detallado en la "
              "diapositiva 12.")
    notas(s, "Cuatro caminos. Ser preciso: el SMS NO se envía solo; la app abre la "
             "mensajería con el texto y la ubicación listos, y la persona confirma. El QR "
             "funciona sin red: cualquier cámara lo lee. La red cercana está "
             "implementada y probada en simulación, pero todavía no entre dos teléfonos "
             "reales: por eso va en ámbar.")


def s08_privacidad(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Familia y privacidad")
    titulo(s, "Los datos de tu familia se quedan en tu teléfono.", w=6.6, y=1.15)
    puntos = [
        ("Cifrado en el teléfono.", " «Mi familia» se guarda en una base local cifrada; "
                                    "la clave vive en el almacén seguro de Android."),
        ("Ubicación aproximada.", " Los vecinos ven tu punto a 50–150 m, no tu casa."),
        ("Exacta solo para quien ayuda.", " La ubicación exacta y el contacto se revelan "
                                          "a quien ofrece ayuda con cuenta verificada."),
        ("Consentimiento claro.", " Antes de empezar se explica qué se guarda y por qué "
                                  "(Ley 29733)."),
    ]
    lista(s, M, 2.7, 6.75, 3.9, [[(b, {"font": F_XB}), (t, {})] for b, t in puntos],
          size=16, despues=14, spacing=1.12)
    telefono(s, "mi-familia.png", 7.95, 1.0, 5.4)
    telefono(s, "consentimiento.png", 10.35, 1.55, 4.85)
    pie(s, 8, "Verificación: 104 aserciones pgTAP en la base (permisos, ubicación aproximada, "
              "respuesta solo con cuenta verificada), 0 fallos. Nombre del familiar reemplazado "
              "por uno ficticio.")
    notas(s, "La privacidad es una decisión de diseño, no un texto legal. La base local "
             "usa SQLite cifrado (SQLite3 Multiple Ciphers) y la clave se guarda en el "
             "Keystore. Los demás ven una ubicación desplazada 50–150 m. La exacta solo "
             "se libera a quien ofrece ayuda y está verificado: esto lo corrigió el "
             "BUG-01 y lo prueban la base y las pruebas de integración.")


def s09_accesibilidad(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Accesibilidad")
    titulo(s, "Pensada para quien menos usa apps.", w=7.0, y=1.15)
    filas = [
        ("«Escuchar»", "Un botón lee la pantalla en voz alta."),
        ("Botones grandes", "Mínimo 48 dp de toque; los principales, 56 dp de alto."),
        ("Letra grande", "Pruebas automáticas con texto al 150 % y 200 %, en pantallas angostas."),
        ("Lector de pantalla", "Etiquetas para TalkBack verificadas con pruebas "
                               "automáticas."),
        ("Lenguaje simple", "Frases cortas: «¿Qué pasa?», «Se guarda», «Mi familia»."),
    ]
    y = 2.6
    for t, d in filas:
        texto(s, M, y, 2.7, 0.5, t, size=18, font=F_XB, color=VERDE)
        texto(s, M + 2.85, y + 0.03, 4.6, 0.7, d, size=15.5, spacing=1.08)
        y += 0.82
        linea(s, M, y - 0.13, M + 7.45, y - 0.13)
    telefono(s, "tutorial-sin-internet.png", 9.0, 0.75, 5.95)
    pie(s, 9, "Evidencia: lib/app/theme.dart (toqueMinimo = 48), test/ui/accesibilidad_test.dart, "
              "semantica_acciones_test.dart, ayni_encabezado_test.dart, familiar_form_ui_test.dart. "
              "Falta una prueba con adultos mayores reales.")
    notas(s, "No prometer más de lo verificado: TalkBack está cubierto por pruebas de "
             "semántica, no por una sesión con usuarios ciegos. Lo honesto es decir que "
             "la prueba con adultos mayores es parte del piloto.")


def s10_diferenciacion(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Diferenciación")
    titulo(s, "No reemplaza al 105 ni al 119: cubre lo que pasa entre vecinos.",
           w=11.5, y=1.15)
    pilares = [
        ("01", "Primero sin conexión",
         "Diseñada para la red caída, no adaptada después. Guarda, reintenta y ofrece "
         "caminos alternativos."),
        ("02", "Privacidad por diseño",
         "Ubicación aproximada por defecto. Los datos de la familia no salen del "
         "teléfono."),
        ("03", "Confianza verificable",
         "Solo una cuenta verificada puede ofrecer ayuda y ver la ubicación exacta."),
        ("04", "Suma a lo oficial",
         "Enlaza a Policía (105), Bomberos (116) y SAMU (106). No compite con ellos."),
    ]
    cw = (W - 2 * M - 0.6) / 4
    for i, (n, t, d) in enumerate(pilares):
        x = M + i * (cw + 0.2)
        rect(s, x, 2.75, cw, 0.06, VERDE if i < 3 else ROJO)
        texto(s, x, 3.0, cw, 0.6, n, size=30, font=F_XB,
              color=VERDE if i < 3 else ROJO)
        texto(s, x, 3.75, cw - 0.1, 0.9, t, size=21, font=F_XB, spacing=1.0)
        texto(s, x, 4.65, cw - 0.15, 1.6, d, size=15.5, color=TEXTO_SEC, spacing=1.15)
    pie(s, 10, "Los números 105, 116 y 106 son los que la app incluye en el SOS (texto del QR "
               "y del SMS) y en el directorio de emergencia.")
    notas(s, "La pregunta de un jurado o de una municipalidad será: ¿por qué no basta "
             "WhatsApp o el 119? Respuesta: Ayni no compite con los canales oficiales; "
             "trabaja en el espacio entre vecinos, sin internet y protegiendo datos. No "
             "afirmar nada sobre otras apps que no hayamos medido.")


def s11_evidencias(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s, VERDE_OSC)
    kicker(s, M, 0.8, "Evidencias", RGBColor(0xA9, 0xD8, 0xCE))
    titulo(s, "Lo que mostramos está probado y medido.", color=BLANCO, y=1.15)
    cifras = [("415", "pruebas automáticas de la app", "0 fallos · 16 se omiten sin base local"),
              ("16", "pruebas con Supabase local", "0 fallos (sesiones reales, permisos)"),
              ("104", "verificaciones en la base de datos", "0 fallos tras deshacer y "
                                                            "rehacer migraciones"),
              ("0", "alertas del análisis estático", "flutter analyze")]
    cw = (W - 2 * M) / 4
    for i, (n, t, d) in enumerate(cifras):
        x = M + i * cw
        texto(s, x, 2.35, cw - 0.2, 1.3, n, size=72, font=F_XB, color=BLANCO, spacing=0.9)
        texto(s, x, 3.55, cw - 0.35, 0.8, t, size=17, font=F_SEMI, color=BLANCO,
              spacing=1.05)
        texto(s, x, 4.3, cw - 0.35, 0.7, d, size=13, color=RGBColor(0xC9, 0xDE, 0xD8),
              spacing=1.05)
    rect(s, M, 5.25, W - 2 * M, 0.9, RGBColor(0x0B, 0x5A, 0x4F),
         forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.12)
    texto(s, M + 0.3, 5.36, W - 2 * M - 0.6, 0.7,
          [[("Sin esconder fallos: ", {"font": F_XB}),
            ("el 8 de noviembre, 2 pruebas de integración fallaron al exigir cuenta verificada para "
             "ofrecer ayuda. Se corrigió la prueba y se repitió: 16 de 16.", {})]],
          size=15, color=BLANCO, anchor=MSO_ANCHOR.MIDDLE, spacing=1.1)
    pie(s, 11, "Ejecutado el 8 nov 2026 sobre el commit 9931e7b: flutter test (415 ok, 16 omitidas, "
               "0 fallos), integración --dart-define-from-file=env/local.json (16/16), "
               "supabase/tests/validar_migraciones_limpias.sh (104 aserciones). 144 archivos "
               "Dart, ~34 800 líneas.", oscuro=True)
    notas(s, "Diapositiva de credibilidad. Los números son del 8 de noviembre de 2026. Mencionar el fallo "
             "voluntariamente: dos pruebas fallaron porque endurecimos la seguridad y la "
             "prueba no lo reflejaba; se corrigió en el commit 9931e7b. Las 16 omitidas "
             "en la corrida normal son las mismas 16 de integración que se ejecutan "
             "aparte contra Supabase local.")


def s12_estado(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Estado real")
    titulo(s, "Qué está listo y qué todavía no.", y=1.15)
    cols = [
        ("Listo", "Probado con pruebas y en emulador", VERDE, VERDE_CLARO,
         ["SOS sin internet y cola de envío", "SMS prellenado y código QR",
          "«Mi familia» cifrada en el teléfono", "Ubicación aproximada y permisos en la base",
          "Accesibilidad básica (voz, tamaños, etiquetas)"]),
        ("Parcial", "Implementado, sin validar en campo", AMBAR, AMBAR_CLARO,
         ["Red cercana (Nearby): probada solo en simulación",
          "Sin prueba aún en teléfonos físicos",
          "Sin prueba aún con usuarios reales",
          "Defecto conocido de Nearby con corrección propuesta"]),
        ("Experimento", "Diseñado, no activo", TEXTO_SEC, GRIS_CLARO,
         ["Malla de varios saltos: solo el diseño, desactivada", "iOS: no probado",
          "Reconocimiento facial: fuera de alcance (datos biométricos)"]),
    ]
    cw = (W - 2 * M - 0.5) / 3
    for i, (t, sub, col, fcol, items) in enumerate(cols):
        x = M + i * (cw + 0.25)
        rect(s, x, 2.35, cw, 0.08, col)
        texto(s, x, 2.6, cw, 0.5, t, size=24, font=F_XB, color=col)
        texto(s, x, 3.1, cw, 0.4, sub, size=13.5, color=TEXTO_SEC)
        lista(s, x, 3.65, cw - 0.1, 3.0, items, size=15, color_punto=col, despues=9)
    pie(s, 12, "Fuentes internas: docs/ayni-2.0/diagnostico-nearby-mesh.md y "
               "prueba-fisica-nearby.md (estado: NO EJECUTADA). Detalle en "
               "EVIDENCIAS-Y-FUENTES.md.")
    notas(s, "Esta diapositiva protege la credibilidad de todo lo anterior. Decirlo "
             "sin pedir disculpas: sabemos exactamente qué falta. Lo más importante "
             "pendiente es la prueba con dos teléfonos reales sin internet, y la prueba "
             "con personas. Eso es lo que el piloto resuelve.")


def s13_impacto(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Impacto potencial")
    titulo(s, "Un piloto de 90 días diría si funciona en la calle.", w=11.5, y=1.15)
    texto(s, M, 2.2, 11, 0.5, "Qué mediríamos (aún no hay resultados de campo):",
          size=17, color=TEXTO_SEC)
    kpis = [("Entrega", "% de SOS de simulacro que llegan a alguien con la red apagada."),
            ("Tiempo", "Minutos hasta la primera respuesta de un vecino verificado."),
            ("Inclusión", "% de adultos mayores que completan un SOS sin ayuda."),
            ("Confianza", "Vecinos verificados por cuadra y reportes falsos detectados.")]
    cw = (W - 2 * M - 0.6) / 4
    for i, (t, d) in enumerate(kpis):
        x = M + i * (cw + 0.2)
        rect(s, x, 2.95, cw, 1.95, BLANCO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.06,
             linea=(LINEA, 1))
        texto(s, x + 0.25, 3.15, cw - 0.5, 0.5, t, size=21, font=F_XB, color=VERDE)
        texto(s, x + 0.25, 3.75, cw - 0.5, 1.5, d, size=15.5, spacing=1.15)
    texto(s, M, 5.2, 11.8, 1.3,
          [[("Para el Estado: ", {"font": F_XB, "color": VERDE}),
            ("resiliencia comunitaria que se puede probar en un simulacro, con datos "
             "personales protegidos y medición desde el día uno.", {})],
           [("Para empresas: ", {"font": F_XB, "color": VERDE}),
            ("patrocinar un piloto social con indicadores auditables, en un barrio "
             "concreto.", {})]],
          size=17, spacing=1.12, after=8)
    pie(s, 13, "Indicadores propuestos para el piloto. No se presentan metas numéricas porque "
               "aún no hay línea base.")
    notas(s, "No inventar impacto. Decir: estos son los indicadores; las metas se fijan "
             "con la municipalidad tras medir la línea base en el primer simulacro.")


def s14_ruta(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s)
    kicker(s, M, 0.8, "Hoja de ruta")
    titulo(s, "De prototipo a piloto en tres pasos.", w=11, y=1.15)
    fases = [("Ahora · semanas 1–4", "Validar en campo", VERDE,
              ["Prueba sin internet en 2 teléfonos Android reales",
               "Corregir el defecto conocido de Nearby",
               "Sesiones de uso con adultos mayores"]),
             ("Piloto · meses 2–4", "Un barrio, un simulacro", ROJO,
              ["Convenio con una municipalidad", "Verificación de vecinos con el barrio",
               "Simulacro con medición de los 4 indicadores"]),
             ("Después · según resultados", "Escalar con evidencia", TEXTO_SEC,
              ["Malla de varios saltos con cifrado", "Panel para la municipalidad",
               "Versión iOS"])]
    cw = (W - 2 * M - 0.5) / 3
    y_eje = 2.55
    linea(s, M, y_eje, W - M, y_eje, LINEA, 2)
    for i, (cuando, t, col, items) in enumerate(fases):
        x = M + i * (cw + 0.25)
        rect(s, x, y_eje - 0.14, 0.28, 0.28, col, forma=MSO_SHAPE.OVAL)
        texto(s, x, 2.85, cw, 0.4, cuando, size=14, font=F_SEMI, color=col)
        texto(s, x, 3.25, cw, 0.6, t, size=24, font=F_XB)
        lista(s, x, 3.95, cw - 0.2, 2.6, items, size=15.5, color_punto=col, despues=9)
    pie(s, 14, "Plazos propuestos por el equipo; dependen del acuerdo con la municipalidad "
               "y de los recursos del piloto.")
    notas(s, "Lo primero es lo que más riesgo quita: probar en dos teléfonos reales. "
             "Luego el piloto. Lo último es escalar, y solo si los indicadores lo "
             "justifican.")


def s15_propuesta(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    fondo(s, VERDE)
    kicker(s, M, 0.8, "Propuesta", RGBColor(0xC6, 0xE6, 0xDF))
    titulo(s, "Un barrio, un simulacro, 90 días.", color=BLANCO, y=1.15, size=46)
    pedidos = [("Jurado", "Llevar Ayni a la etapa de piloto: mentoría y una conexión con "
                          "un gobierno local."),
               ("Empresas", "Dos o más teléfonos Android para la prueba de campo y apoyo "
                            "para la difusión en el barrio."),
               ("Municipalidad", "Un barrio y un simulacro. Nosotros ponemos la app, la "
                                 "capacitación y la medición.")]
    y = 2.6
    for t, d in pedidos:
        texto(s, M, y, 2.9, 0.5, t, size=22, font=F_XB, color=BLANCO)
        texto(s, M + 3.0, y + 0.02, 8.5, 0.8, d, size=19, color=RGBColor(0xE6, 0xF2, 0xEF),
              spacing=1.12)
        y += 1.0
        linea(s, M, y - 0.2, W - M, y - 0.2, RGBColor(0x3D, 0x8A, 0x7F), 1)
    texto(s, M, 5.75, 8, 0.6, "Ayni: hoy por ti, mañana por mí.", size=26, font=F_XB,
          color=BLANCO)
    texto(s, M, 6.35, 8, 0.4, "[Equipo · correo · teléfono de contacto]", size=14,
          color=RGBColor(0xC6, 0xE6, 0xDF))
    pie(s, 15, oscuro=True)
    notas(s, "Cerrar con un pedido concreto según quién escucha. En la hackathon: el "
             "jurado. Si es una empresa o una municipalidad, quedarse solo con su fila. "
             "Última frase: «Ayni: hoy por ti, mañana por mí». Reemplazar el marcador "
             "de contacto antes de presentar.")


DIAPOSITIVAS = [s01_portada, s02_problema, s03_consecuencias, s04_oportunidad,
                s05_solucion, s06_demo, s07_canales, s08_privacidad, s09_accesibilidad,
                s10_diferenciacion, s11_evidencias, s12_estado, s13_impacto, s14_ruta,
                s15_propuesta]


def construir() -> Path:
    faltan = [p for p in ("inicio-sin-internet.png", "sos-mantener.png", "sos-que-pasa.png",
                          "sos-cancelable.png", "sos-guardado.png", "sos-qr.png",
                          "mi-familia.png", "consentimiento.png",
                          "tutorial-sin-internet.png") if not (CAPTURAS / p).exists()]
    if faltan:
        sys.exit(f"Faltan capturas en {CAPTURAS}: {faltan}")
    prs = Presentation()
    prs.slide_width = Inches(W)
    prs.slide_height = Inches(H)
    for fn in DIAPOSITIVAS:
        fn(prs)
    prs.core_properties.title = "Ayni 2.0 — Cuando la señal se cae, el barrio sigue conectado"
    prs.core_properties.author = "Equipo Ayni"
    prs.save(SALIDA)
    return SALIDA


def exportar(pptx: Path) -> None:
    soffice = shutil.which("soffice") or shutil.which("libreoffice")
    pdftoppm = shutil.which("pdftoppm")
    if not soffice or not pdftoppm:
        sys.exit("Para --pdf se necesitan soffice y pdftoppm.")
    subprocess.run([soffice, "--headless", "--convert-to", "pdf", "--outdir", str(AQUI),
                    str(pptx)], check=True, capture_output=True)
    pdf = pptx.with_suffix(".pdf")
    render = AQUI / "render"
    if render.exists():
        shutil.rmtree(render)
    render.mkdir()
    subprocess.run([pdftoppm, "-png", "-r", "80", str(pdf), str(render / "diapo")],
                   check=True)
    print(f"PDF: {pdf}\nPNG: {render}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--pdf", action="store_true", help="exportar PDF y PNG de revisión")
    a = ap.parse_args()
    out = construir()
    print(f"PPTX: {out} ({len(DIAPOSITIVAS)} diapositivas)")
    if a.pdf:
        exportar(out)
