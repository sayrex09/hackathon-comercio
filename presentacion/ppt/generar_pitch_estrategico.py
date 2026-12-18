"""Genera AYNI_2_0_Pitch_Estrategico.pptx (y su PDF) — pitch comercial para pilotos.

Uso:
    .venv/bin/python generar_pitch_estrategico.py          # pptx + pdf + render/ PNG
    .venv/bin/python generar_pitch_estrategico.py --solo-pptx

Todo es editable en PowerPoint: textos, formas, tablas y el gráfico de pruebas.
Las únicas imágenes son capturas reales de la app (carpeta capturas/), tomadas con
adb en el emulador con datos de demostración (supabase/seed.sql) y con el nombre
de la cuenta sustituido por uno ficticio.

Cifras: cada número de la presentación está en AYNI_2_0_Evidencias.md con su fuente
o el comando y commit que lo produjo.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys

from pptx import Presentation
from pptx.chart.data import CategoryChartData
from pptx.dml.color import RGBColor
from pptx.enum.chart import XL_CHART_TYPE, XL_LEGEND_POSITION
from pptx.enum.shapes import MSO_CONNECTOR, MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.util import Emu, Inches, Pt

AQUI = os.path.dirname(os.path.abspath(__file__))
CAP = os.path.join(AQUI, "capturas")
SALIDA = os.path.join(AQUI, "AYNI_2_0_Pitch_Estrategico.pptx")

# ---------------------------------------------------------------- identidad
VERDE = RGBColor(0x0D, 0x6B, 0x5E)
VERDE_OSC = RGBColor(0x08, 0x47, 0x3F)
VERDE_CLARO = RGBColor(0xDD, 0xEE, 0xE9)
ROJO = RGBColor(0xC6, 0x2F, 0x1B)
ROJO_OSC = RGBColor(0x8E, 0x1F, 0x11)
ROJO_CLARO = RGBColor(0xF7, 0xE1, 0xDC)
CREMA = RGBColor(0xFA, 0xF7, 0xF2)
ARENA = RGBColor(0xEF, 0xE8, 0xDC)
TINTA = RGBColor(0x1A, 0x24, 0x21)
GRIS = RGBColor(0x5B, 0x66, 0x62)
GRIS_CLARO = RGBColor(0xD9, 0xD4, 0xCA)
BLANCO = RGBColor(0xFF, 0xFF, 0xFF)
OCRE = RGBColor(0xB7, 0x79, 0x1F)
OCRE_CLARO = RGBColor(0xF6, 0xE9, 0xD2)
MORADO = RGBColor(0x5B, 0x3F, 0x8C)
MORADO_CLARO = RGBColor(0xE9, 0xE3, 0xF2)
FONT = "Figtree"

# Niveles de evidencia (Fase 1). Mismo texto que AYNI_2_0_Evidencias.md.
NIVEL = {
    1: ("Implementado y verificado", VERDE, VERDE_CLARO),
    2: ("Implementado · falta validar", OCRE, OCRE_CLARO),
    3: ("Prototipo experimental", ROJO, ROJO_CLARO),
    4: ("Propuesta de investigación", MORADO, MORADO_CLARO),
    5: ("Visión futura", GRIS, ARENA),
}

COMMIT = "6886781"
FECHA = "8 de noviembre de 2026"

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
W, H = 13.333, 7.5
BLANK = prs.slide_layouts[6]


# ---------------------------------------------------------------- utilidades
def _sin_estilo(shape):
    """Quita el estilo de tema (sombra/contorno) que LibreOffice dibuja."""
    st = shape._element.find(qn("p:style"))
    if st is not None:
        shape._element.remove(st)


def caja(s, x, y, w, h, fill=None, line=None, forma=MSO_SHAPE.RECTANGLE, radio=None, grosor=1.0):
    sh = s.shapes.add_shape(forma, Inches(x), Inches(y), Inches(w), Inches(h))
    _sin_estilo(sh)
    if fill is None:
        sh.fill.background()
    else:
        sh.fill.solid()
        sh.fill.fore_color.rgb = fill
    if line is None:
        sh.line.fill.background()
    else:
        sh.line.color.rgb = line
        sh.line.width = Pt(grosor)
    if radio is not None and forma == MSO_SHAPE.ROUNDED_RECTANGLE:
        sh.adjustments[0] = radio
    sh.text_frame.text = ""
    return sh


def texto(s, x, y, w, h, parrafos, size=18, color=TINTA, bold=False, align=PP_ALIGN.LEFT,
          anchor=MSO_ANCHOR.TOP, interlineado=1.08, espacio=0, margen=0.0):
    """parrafos: str | list[str | list[(texto, dict)]]. dict admite size,color,bold."""
    tb = s.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    for lado in ("margin_left", "margin_right", "margin_top", "margin_bottom"):
        setattr(tf, lado, Inches(margen))
    if isinstance(parrafos, str):
        parrafos = [parrafos]
    for i, p in enumerate(parrafos):
        par = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        par.alignment = align
        par.line_spacing = interlineado
        if espacio and i > 0:
            par.space_before = Pt(espacio)
        runs = p if isinstance(p, list) else [(p, {})]
        for t, st in runs:
            r = par.add_run()
            r.text = t
            f = r.font
            f.name = FONT
            f.size = Pt(st.get("size", size))
            f.bold = st.get("bold", bold)
            f.italic = st.get("italic", False)
            f.color.rgb = st.get("color", color)
    return tb


def fondo(s, color):
    bg = s.background.fill
    bg.solid()
    bg.fore_color.rgb = color


def nota(s, t):
    s.notes_slide.notes_text_frame.text = t.strip()


def linea(s, x1, y1, x2, y2, color=GRIS_CLARO, grosor=1.5, flecha=False, guiones=False):
    c = s.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Inches(x1), Inches(y1), Inches(x2), Inches(y2))
    c.line.color.rgb = color
    c.line.width = Pt(grosor)
    ln = c.line._get_or_add_ln()
    if guiones:
        d = ln.makeelement(qn("a:prstDash"), {"val": "dash"})
        ln.append(d)
    if flecha:
        t = ln.makeelement(qn("a:tailEnd"), {"type": "triangle", "w": "med", "len": "med"})
        ln.append(t)
    return c


def chip(s, x, y, nivel, w=None, sobre_oscuro=False):
    """Etiqueta de estado de verificación (Fase 1)."""
    t, fg, bgc = NIVEL[nivel]
    w = w or (0.32 + 0.085 * len(t))
    b = caja(s, x, y, w, 0.34, fill=BLANCO if sobre_oscuro else bgc, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.5)
    caja(s, x + 0.13, y + 0.12, 0.1, 0.1, fill=fg, forma=MSO_SHAPE.OVAL)
    texto(s, x + 0.3, y, w - 0.32, 0.34, t, size=10.5, color=fg, bold=True, anchor=MSO_ANCHOR.MIDDLE)
    return b


def etiqueta(s, x, y, t, color=VERDE, size=12):
    """Sobretítulo en versalitas del bloque narrativo."""
    texto(s, x, y, 8, 0.35, t.upper(), size=size, color=color, bold=True)


def telefono(s, archivo, x, y, alto, sombra=True):
    """Marco de teléfono (formas editables) con la captura real dentro."""
    ancho = alto * 0.4492  # proporción de las capturas (1344x2992)
    marco = 0.09
    if sombra:
        caja(s, x + 0.06, y + 0.08, ancho + 2 * marco, alto + 2 * marco, fill=GRIS_CLARO,
             forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.09)
    caja(s, x, y, ancho + 2 * marco, alto + 2 * marco, fill=TINTA, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.09)
    s.shapes.add_picture(os.path.join(CAP, archivo), Inches(x + marco), Inches(y + marco),
                         Inches(ancho), Inches(alto))
    return ancho + 2 * marco


def pie(s, n, oscuro=False):
    c = BLANCO if oscuro else GRIS
    texto(s, 0.6, 7.05, 6, 0.3, "AYNI 2.0 · Propuesta de piloto", size=9.5, color=c)
    texto(s, W - 1.6, 7.05, 1.0, 0.3, f"{n:02d} / 15", size=9.5, color=c, align=PP_ALIGN.RIGHT)


def frase(s, x, y, w, t, color=TINTA, size=34, h=1.5):
    return texto(s, x, y, w, h, t, size=size, color=color, bold=True, interlineado=1.0)


def punto(s, x, y, w, titulo, cuerpo, color=VERDE, size_t=15, size_c=13, alto=0.95):
    caja(s, x, y + 0.06, 0.06, alto - 0.2, fill=color)
    texto(s, x + 0.22, y, w - 0.22, alto,
          [[(titulo, {"bold": True, "size": size_t, "color": TINTA})], [(cuerpo, {"size": size_c, "color": GRIS})]],
          interlineado=1.05, espacio=2)


def callout(s, x, y, w, t, color=VERDE, num=None):
    if num is not None:
        caja(s, x, y, 0.42, 0.42, fill=color, forma=MSO_SHAPE.OVAL)
        texto(s, x, y, 0.42, 0.42, str(num), size=14, color=BLANCO, bold=True,
              align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
        x += 0.58
        w -= 0.58
    texto(s, x, y - 0.02, w, 0.9, t, size=14, color=TINTA, interlineado=1.05)


def nueva(color=CREMA):
    s = prs.slides.add_slide(BLANK)
    fondo(s, color)
    return s


# =============================================================== 01 PORTADA
s = nueva(VERDE_OSC)
caja(s, 7.6, 0, W - 7.6, H, fill=VERDE)
# patrón andino sobrio: escalonado (chakana estilizada) en formas editables
for i, (dx, dy) in enumerate([(0, 0), (0.35, 0.35), (0.7, 0.7), (1.05, 1.05)]):
    caja(s, 8.15 + dx, 0.55 + dy, 0.35, 0.35, fill=VERDE_OSC if i % 2 == 0 else VERDE_CLARO)
etiqueta(s, 0.8, 1.15, "Propuesta de piloto · Perú · " + FECHA, color=VERDE_CLARO, size=12)
texto(s, 0.8, 1.6, 6.6, 1.6, "AYNI", size=104, color=BLANCO, bold=True)
frase(s, 0.8, 3.4, 6.5, "De vecinos conectados a comunidades preparadas.", color=BLANCO, size=34, h=1.6)
texto(s, 0.8, 5.0, 6.2, 1.0,
      "Una app para encontrar servicios de confianza cerca de casa, ayudarse entre vecinos "
      "y organizar el apoyo cuando llega una emergencia.",
      size=16, color=VERDE_CLARO, interlineado=1.15)
chip(s, 0.8, 6.15, 2, sobre_oscuro=True)
texto(s, 3.75, 6.15, 3.6, 0.34, "App Android en desarrollo, probada en emulador", size=11,
      color=VERDE_CLARO, anchor=MSO_ANCHOR.MIDDLE)
telefono(s, "inicio.png", 9.15, 0.75, 6.0)
pie(s, 1, oscuro=True)
nota(s, f"""
IDEA CENTRAL: Ayni es una app de barrio que sirve todos los días y que, por eso mismo, está lista para ayudar en una emergencia.

QUÉ DECIR (30 s): «Buenos días. Les vamos a hablar de algo que todos hemos vivido: necesitar a alguien de confianza, cerca, y no saber a quién llamar. Ayni nace para eso. Y lo que se construye en un día normal es lo que nos sostiene en un día difícil.»

CAPTURA: pantalla de Inicio real de la app (commit {COMMIT}, emulador Android, datos de demostración). El nombre «Rosa» es ficticio. Se ve con letra grande porque el emulador usa letra al 200 %: es una buena oportunidad para decir que la app está pensada para adultos mayores.

EVIDENCIA: nivel 2 — la app existe y pasa sus pruebas automáticas, pero no se ha probado con vecinos reales ni en teléfonos físicos.

TRANSICIÓN: «Empecemos por un martes cualquiera en el barrio.»
""")

# =============================================================== 02 PROBLEMA
s = nueva()
etiqueta(s, 0.8, 0.7, "I · Servicios vecinales")
frase(s, 0.8, 1.05, 11.5, "Se va la luz en casa. ¿A quién llamas?", size=44, h=1.0)
texto(s, 0.8, 2.0, 11, 0.6, "La confianza existe en el barrio. Lo difícil es encontrarla a tiempo.",
      size=20, color=GRIS)
# antes / después
caja(s, 0.8, 2.95, 5.75, 3.65, fill=ARENA, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.06)
caja(s, 6.8, 2.95, 5.75, 3.65, fill=VERDE, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.06)
texto(s, 1.15, 3.2, 5, 0.4, "HOY", size=13, color=GRIS, bold=True)
texto(s, 7.15, 3.2, 5, 0.4, "CON AYNI", size=13, color=VERDE_CLARO, bold=True)
antes = [("Preguntas en grupos y esperas", "Las recomendaciones se pierden entre mensajes."),
         ("No sabes si es de confianza", "Nadie del barrio puede respaldarlo."),
         ("Buscas lejos", "Tiempo y pasajes para un trabajo que estaba a la vuelta.")]
despues = [("Oficios ordenados por cercanía", "Primero los que están más cerca de ti."),
           ("Vistos buenos de vecinos", "Ves cuántos vecinos lo recomiendan."),
           ("Contacto en un toque", "Llamar o escribir por WhatsApp.")]
for i, (t, c) in enumerate(antes):
    y = 3.7 + i * 0.92
    texto(s, 1.15, y, 5.2, 0.9, [[(t, {"bold": True, "size": 16})], [(c, {"size": 13, "color": GRIS})]])
for i, (t, c) in enumerate(despues):
    y = 3.7 + i * 0.92
    texto(s, 7.15, y, 5.2, 0.9, [[(t, {"bold": True, "size": 16, "color": BLANCO})],
                                [(c, {"size": 13, "color": VERDE_CLARO})]])
pie(s, 2)
nota(s, """
IDEA CENTRAL: el problema no es que falten electricistas o gasfiteros; es que no sabemos cuál es cercano y de confianza.

QUÉ DECIR: «Todos lo hemos hecho: preguntar en el grupo del edificio, esperar respuestas, terminar llamando a alguien lejano. Mientras tanto, a dos cuadras hay un vecino que hace ese trabajo y que otros vecinos ya conocen.»

CIFRAS: ninguna. No tenemos un estudio propio sobre cuánto tiempo o dinero pierde una familia buscando un servicio; por eso no damos números. Ese es uno de los indicadores que mediría el piloto (diapositiva 14).

EVIDENCIA: la columna «Con Ayni» describe funciones que se ven en las capturas de las diapositivas 3 y 4 (nivel 1 en servidor local, nivel 2 en uso real).

TRANSICIÓN: «Veamos cómo lo resuelve Rosa, una vecina de Miraflores.» (Rosa es un personaje; Miraflores es la zona de los datos de demostración.)
""")

# =============================================================== 03 SERVICIOS CERCANOS
s = nueva()
etiqueta(s, 0.8, 0.7, "I · Servicios vecinales")
frase(s, 0.8, 1.05, 6.2, "El mejor servicio puede estar a una cuadra.", size=36, h=1.4)
texto(s, 0.8, 2.5, 5.9, 0.9,
      "Rosa necesita un electricista. Abre Ayni, toca «Electricidad» y ve primero al más cercano.",
      size=17, color=GRIS, interlineado=1.15)
callout(s, 0.8, 3.55, 5.6, [[("Descubre oficios y productos del barrio", {"bold": True})],
                            [("Gasfitería, costura, clases, bodega, cuidados y más.", {"color": GRIS, "size": 13})]], num=1)
callout(s, 0.8, 4.45, 5.6, [[("Ordenados por cercanía", {"bold": True})],
                            [("Menos tiempo y menos pasajes para lo cotidiano.", {"color": GRIS, "size": 13})]], num=2)
callout(s, 0.8, 5.35, 5.6, [[("Clientes cerca para quien trabaja por su cuenta", {"bold": True})],
                            [("El oficio del vecino se vuelve visible en su propia zona.", {"color": GRIS, "size": 13})]], num=3)
chip(s, 0.8, 6.4, 1)
texto(s, 3.45, 6.4, 3.6, 0.34, "con Supabase local, en emulador", size=11, color=GRIS, anchor=MSO_ANCHOR.MIDDLE)
telefono(s, "servicios.png", 7.0, 0.75, 5.7)
telefono(s, "mapa.png", 9.95, 0.75, 5.7)
texto(s, 7.0, 6.6, 2.75, 0.3, "Catálogo de oficios", size=11, color=GRIS, align=PP_ALIGN.CENTER)
texto(s, 9.95, 6.6, 2.75, 0.3, "Mapa del barrio · radio 500 m", size=11, color=GRIS, align=PP_ALIGN.CENTER)
pie(s, 3)
nota(s, f"""
IDEA CENTRAL: Ayni es primero una herramienta de economía de proximidad.

QUÉ DECIR: «Rosa entra a Servicios y ve los oficios de su barrio. En el mapa ve lo que hay a 500 metros, a un kilómetro, a tres. No tiene que cruzar la ciudad para un trabajo pequeño, y el electricista del barrio consigue clientes en su propia zona.»

CAPTURAS: «Servicios» y «Mapa», reales, del emulador con datos de demostración (supabase/seed.sql). Las distancias y los iconos del mapa son de esos datos de prueba, no de usuarios reales.

EVIDENCIA: catálogo, filtros y distancia aproximada probados con Supabase local (pruebas de integración en el commit {COMMIT}). Sin usuarios reales todavía.

NO DECIR: que ahorra un número concreto de soles o minutos; eso lo medirá el piloto.

TRANSICIÓN: «Pero cerca no basta. Rosa quiere saber si es de confianza.»
""")

# =============================================================== 04 VISTO BUENO
s = nueva()
telefono(s, "electricista-detalle.png", 0.9, 0.75, 5.7)
telefono(s, "electricidad.png", 3.85, 1.35, 5.1, sombra=False)
etiqueta(s, 7.1, 0.7, "I · Servicios vecinales")
frase(s, 7.1, 1.05, 5.6, "La reputación la construyen los vecinos.", size=36, h=1.4)
texto(s, 7.1, 2.5, 5.5, 0.9, "José Huamán tiene 3 vistos buenos de vecinos y está a unos 260 m de Rosa.",
      size=17, color=GRIS, interlineado=1.15)
punto(s, 7.1, 3.45, 5.5, "Visto Bueno Vecinal",
      "Un vecino respalda a otro. Las reglas del aval se comprueban en la base de datos, no solo en la pantalla.")
punto(s, 7.1, 4.45, 5.5, "Ubicación aproximada",
      "Se muestra un punto cercano, nunca la casa exacta del trabajador.")
punto(s, 7.1, 5.45, 5.5, "Contacto directo",
      "Botones para llamar o escribir por WhatsApp.")
chip(s, 7.1, 6.45, 1)
texto(s, 9.75, 6.45, 3.2, 0.34, "aval y privacidad · pruebas de base de datos", size=11, color=GRIS,
      anchor=MSO_ANCHOR.MIDDLE)
pie(s, 4)
nota(s, f"""
IDEA CENTRAL: la confianza es el producto. El Visto Bueno Vecinal convierte la recomendación de boca en boca en algo visible.

QUÉ DECIR: «Rosa ve a José, electricista, a unos 260 metros. Tres vecinos le dieron su visto bueno. Ve un precio de referencia y puede llamarlo o escribirle por WhatsApp. Fíjense: la app no muestra dónde vive José, solo un punto aproximado.»

CAPTURAS: lista «Electricidad» y ficha del servicio, reales. «José Huamán» es un nombre de los datos de demostración, no una persona real.

EVIDENCIA (detalle en AYNI_2_0_Evidencias.md):
- Reglas del aval y privacidad: pruebas pgTAP «privacidad_permisos» (104 aserciones en total, 0 fallos, commit {COMMIT}).
- Ubicación aproximada: prueba de integración «otro vecino ve ubicación aproximada (50–150 m)».
- Los botones «Llamar» y «WhatsApp» existen en la app; abrir el marcador o WhatsApp en un teléfono físico no se ha comprobado (nivel 2).

TRANSICIÓN: «José arregla la luz. Pero esa tarde Rosa necesita algo más, y esta vez no quiere pagar.»
""")

# =============================================================== 05 FAVORES
s = nueva()
etiqueta(s, 0.8, 0.7, "I · Cadena de favores")
frase(s, 0.8, 1.05, 6.4, "Hoy por ti, mañana por mí.", size=36, h=0.9)
texto(s, 0.8, 1.95, 4.6, 0.9,
      "Rosa necesita una escalera por dos horas. Lo publica en Favores y un vecino se la presta, sin dinero.",
      size=17, color=GRIS, interlineado=1.15)
punto(s, 0.8, 3.0, 4.6, "Pide, ofrece, presta, dona o intercambia",
      "Una publicación sencilla, en 3 pasos.")
punto(s, 0.8, 4.0, 4.6, "El contacto se protege",
      "El teléfono de Rosa solo se muestra a quien ofrece ayuda.")
chip(s, 0.8, 5.05, 1)
texto(s, 0.8, 5.45, 4.6, 0.3, "contacto protegido · prueba de integración", size=11, color=GRIS)
telefono(s, "publicar.png", 5.6, 2.95, 3.0)
telefono(s, "favor-escalera.png", 7.4, 0.75, 5.0)
telefono(s, "favores-ofrecen.png", 10.0, 0.75, 5.0)
caja(s, 0, 6.15, W, 0.85, fill=VERDE)
texto(s, 0.8, 6.15, 11.8, 0.85,
      "«Ayni transforma la proximidad en oportunidades y la confianza vecinal en colaboración.»",
      size=21, color=BLANCO, bold=True, anchor=MSO_ANCHOR.MIDDLE)
pie(s, 5, oscuro=True)
nota(s, """
IDEA CENTRAL: Ayni no es solo un directorio de servicios pagados; también mueve la ayuda que no se cobra.

QUÉ DECIR: «Rosa publica: “Necesito una escalera por 2 horas, para cambiar un foco alto”. Un vecino toca “Puedo ayudar”. Recién entonces, y si el servidor lo autoriza, ve el contacto de Rosa. Otros vecinos ofrecen cosas: ropa de bebé, herramientas, una mano con la mudanza.»

CIERRE DEL BLOQUE I (decirlo despacio): «Ayni transforma la proximidad en oportunidades y la confianza vecinal en colaboración.»

CAPTURAS: «Publicar» (paso 1 de 3), el favor «Necesito una escalera por 2 horas» y la lista de favores que se ofrecen. Todos son datos de demostración.

EVIDENCIA: prueba de integración «contacto de un pedido: oculto hasta ofrecer ayuda» (pasa en el commit 6886781 con Supabase local).

TRANSICIÓN: pausa. Cambiar el tono. Pasar a la diapositiva roja.
""")

# =============================================================== 06 TRANSICIÓN EMERGENCIA
s = nueva(ROJO)
caja(s, 0, 0, 0.35, H, fill=ROJO_OSC)
etiqueta(s, 0.95, 0.85, "II · Emergencias", color=ROJO_CLARO)
frase(s, 0.95, 1.4, 11.0, "Pero ¿qué ocurre cuando una necesidad cotidiana se convierte en una emergencia?",
      color=BLANCO, size=44, h=2.4)
caja(s, 0.95, 4.15, 11.4, 0.02, fill=ROJO_CLARO)
texto(s, 0.95, 4.4, 3.2, 1.4, [[("7,9", {"size": 54, "bold": True, "color": BLANCO})],
                               [("magnitud del sismo de Pisco, 2007", {"size": 13, "color": ROJO_CLARO})]])
texto(s, 4.3, 4.4, 3.2, 1.4, [[("596", {"size": 54, "bold": True, "color": BLANCO})],
                              [("personas fallecidas (INDECI)", {"size": 13, "color": ROJO_CLARO})]])
texto(s, 7.7, 4.45, 4.7, 1.6,
      [[("«Los servicios de agua, luz, teléfono e Internet, colapsaron totalmente en Pisco.»",
         {"size": 17, "bold": True, "color": BLANCO})],
       [("INDECI, Compendio Estadístico 2007 · magnitud: IGP", {"size": 11, "color": ROJO_CLARO})]],
      interlineado=1.1, espacio=6)
texto(s, 0.95, 6.3, 11.4, 0.5,
      "Ayni no sustituye a los servicios oficiales de emergencia. Ayuda a que los vecinos se organicen mientras llegan.",
      size=14, color=BLANCO, bold=True)
pie(s, 6, oscuro=True)
nota(s, """
IDEA CENTRAL: las relaciones que Ayni crea en un día normal son las que más sirven en un día de crisis.

QUÉ DECIR: «Pero ¿qué ocurre cuando una necesidad cotidiana se convierte en una emergencia? En agosto de 2007, en Pisco, un sismo de magnitud 7,9 dejó 596 fallecidos según INDECI. El informe dice que el agua, la luz, el teléfono e Internet colapsaron totalmente. En esas horas, quienes están cerca son los vecinos.»

FUENTES (AYNI_2_0_Evidencias.md, sección Perú): 596 fallecidos y la cita textual del colapso vienen del Compendio Estadístico 2007 de INDECI (leído en el PDF que publica el Congreso); la magnitud 7,9 Mw viene del informe preliminar del IGP (Tavera, Bernal y Salas). El IGP habla de unos 600 fallecidos en una nota de 2020: si alguien lo menciona, ambas cifras son públicas y redondean lo mismo.

ACLARAR SIEMPRE: Ayni no reemplaza al 105, a los bomberos ni a Defensa Civil. La app muestra el botón «Llamar al 105» en la pantalla del SOS.

TRANSICIÓN: «Veamos qué hace Rosa si esta vez la emergencia es real.»
""")

# =============================================================== 07 SOS Y ESTADOS
s = nueva()
etiqueta(s, 0.8, 0.6, "II · Emergencias", color=ROJO)
frase(s, 0.8, 0.95, 7.2, "Ayni nunca dice «enviado» si no puede demostrarlo.", size=32, h=1.2)
texto(s, 0.8, 2.15, 7.0, 0.6, "Cada SOS muestra en qué punto real está. Cuatro estados, cuatro pruebas distintas:",
      size=15, color=GRIS)
estados = [
    ("1", "Guardado en el teléfono", "Sin señal, el SOS queda en el celular. No se marca «enviado».", 1),
    ("2", "Entregado a un celular cercano", "Por Nearby, sin Internet. Probado solo en simulación.", 3),
    ("3", "Recibido por el servidor", "Al volver la señal se sincroniza, sin duplicados.", 1),
    ("4", "Atendido por una persona", "Un vecino verificado avisa «Voy en camino». No significa rescate.", 1),
]
for i, (n, t, c, nv) in enumerate(estados):
    y = 2.85 + i * 0.95
    col = NIVEL[nv][1]
    caja(s, 0.8, y, 0.5, 0.5, fill=col, forma=MSO_SHAPE.OVAL)
    texto(s, 0.8, y, 0.5, 0.5, n, size=16, color=BLANCO, bold=True, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
    if i < 3:
        linea(s, 1.05, y + 0.52, 1.05, y + 0.93, color=GRIS_CLARO, grosor=2)
    texto(s, 1.5, y - 0.03, 3.7, 0.9, [[(t, {"bold": True, "size": 15})], [(c, {"size": 12, "color": GRIS})]],
          interlineado=1.03)
    chip(s, 5.25, y + 0.07, nv, w=2.55)
texto(s, 0.8, 6.65, 7, 0.35, "También: directorio de emergencia, SMS y código QR (falta validar en teléfonos físicos).",
      size=11.5, color=GRIS)
telefono(s, "sos-que-pasa.png", 8.35, 0.75, 5.65)
telefono(s, "sos-guardado.png", 10.85, 0.75, 5.65)
pie(s, 7)
nota(s, f"""
IDEA CENTRAL: en una emergencia, una app que miente sobre el envío es peor que no tener app. Ayni distingue cuatro estados.

QUÉ DECIR: «Rosa toca SOS y elige qué pasa. Si no hay señal, la app le dice la verdad: “Tu SOS está guardado. Se enviará cuando vuelva la señal”, y le ofrece otras vías: red cercana, SMS o un código QR que otro vecino puede leer. Y siempre a la vista: llamar al 105.»

LOS CUATRO ESTADOS (precisión obligatoria):
1. Guardado: prueba de integración «sin red queda solo en el teléfono: ni “enviado” ni fila remota». Nivel 1.
2. Entregado a un celular cercano (Nearby): probado en simulación en computadora; la prueba con dos teléfonos físicos NO se ha hecho (docs/ayni-2.0/prueba-fisica-nearby.md). Nivel 3.
3. Recibido por el servidor: prueba «cola offline → reconexión → sin duplicados en Postgres», con Supabase local. Nivel 1 en local; sin servidor de producción.
4. Atendido por una persona: prueba «ofrecer ayuda autoriza la ubicación exacta; “voy en camino”…» y BUG-01 (solo cuentas verificadas pueden responder). Significa que un vecino dijo que va; NO que llegaron rescatistas.

SMS y QR: los botones existen; el SMS abre la app de mensajes con el texto ya escrito y el QR se genera en pantalla. No se ha comprobado en teléfonos físicos (nivel 2).

NO DECIR NUNCA: «el SOS llega a los rescatistas».

TRANSICIÓN: «¿Y si no hay Internet durante horas?»
""")

# =============================================================== 08 SIN INTERNET
s = nueva()
telefono(s, "pendientes.png", 0.9, 0.75, 5.65)
telefono(s, "sos-qr.png", 3.75, 0.75, 5.65)
etiqueta(s, 7.0, 0.7, "II · Emergencias", color=ROJO)
frase(s, 7.0, 1.05, 5.8, "Sin señal, Ayni no se apaga.", size=36, h=1.3)
texto(s, 7.0, 2.35, 5.6, 0.5, "Guarda, muestra lo que ya sabe y espera la conexión.", size=17, color=GRIS)
punto(s, 7.0, 3.0, 5.6, "Datos guardados en el celular",
      "En una base de datos cifrada: directorio, familia, pedidos pendientes.")
punto(s, 7.0, 3.95, 5.6, "Sincroniza al volver Internet",
      "La cola de envío se vacía sola y no crea duplicados.")
punto(s, 7.0, 4.9, 5.6, "Necesidades en el mapa, con privacidad",
      "Otros vecinos ven una zona de 50 a 150 m, no la casa.")
chip(s, 7.0, 5.95, 1)
texto(s, 9.65, 5.95, 3.4, 0.34, "cola y sincronización · Supabase local", size=11, color=GRIS, anchor=MSO_ANCHOR.MIDDLE)
caja(s, 7.0, 6.45, 5.6, 0.5, fill=ROJO_CLARO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.3)
texto(s, 7.2, 6.45, 5.3, 0.5, "La solidaridad de los días normales se vuelve una red organizada de apoyo.",
      size=12.5, color=ROJO_OSC, bold=True, anchor=MSO_ANCHOR.MIDDLE)
pie(s, 8)
nota(s, f"""
IDEA CENTRAL: offline-first. Lo esencial funciona sin red y se sincroniza después, sin inventar estados.

QUÉ DECIR: «Lo que Rosa necesita en una emergencia ya está en su celular: el directorio, los datos de su familia, sus pedidos. Si no hay señal, todo queda en “Pendientes de envío” y sale solo cuando vuelve Internet, sin duplicarse. Y si necesita ayuda, puede mostrar su SOS como un código QR a otro vecino.»

MENSAJE DEL BLOQUE II: «La solidaridad que existe en tiempos normales puede convertirse en una red organizada de apoyo durante una emergencia.»

EVIDENCIA:
- Base local cifrada: SQLite3MultipleCiphers configurado en ayni_app/pubspec.yaml (sqlite3 source: sqlite3mc).
- Cola y sincronización sin duplicados: prueba de integración con Supabase local, commit {COMMIT}.
- Ubicación de 50 a 150 m: prueba de integración «otro vecino ve ubicación aproximada (50–150 m)».
- Capturas tomadas con el emulador en modo avión, para simular la falta de señal.

LIMITACIÓN: no se ha probado en un corte de red real ni con muchos usuarios a la vez.

TRANSICIÓN: «Hay algo que preocupa más que la casa: la familia.»
""")

# =============================================================== 09 FAMILIA Y FACIAL
s = nueva()
etiqueta(s, 0.8, 0.6, "III · Familia")
frase(s, 0.8, 0.95, 6.3, "En una emergencia, perder el contacto con un familiar es lo más difícil.", size=28, h=1.4)
telefono(s, "mi-familia.png", 0.8, 2.55, 3.95)
telefono(s, "buscar-persona.png", 2.85, 2.55, 3.95)
texto(s, 4.95, 2.55, 2.3, 0.3, "DISPONIBLE HOY", size=10.5, color=VERDE, bold=True)
texto(s, 4.95, 2.85, 2.25, 2.6,
      [[("Registro familiar", {"bold": True, "size": 13.5})],
       [("Guardado solo en el celular, cifrado.", {"size": 12, "color": GRIS})],
       [("Persona buscada o encontrada", {"bold": True, "size": 13.5})],
       [("Sin nombres, fotos ni datos de menores en la publicación.", {"size": 12, "color": GRIS})]],
      interlineado=1.05, espacio=4)
chip(s, 4.95, 5.45, 1, w=2.25)
texto(s, 4.95, 5.85, 2.3, 0.6, "pruebas de familia y pgTAP de búsqueda", size=10.5, color=GRIS)
# panel investigación
caja(s, 7.55, 0.6, 5.2, 6.3, fill=MORADO_CLARO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.04)
chip(s, 7.85, 0.85, 4)
texto(s, 7.85, 1.35, 4.7, 1.0, "Reconocimiento facial: solo como investigación", size=21, color=MORADO,
      bold=True, interlineado=1.0)
texto(s, 7.85, 2.3, 4.6, 0.6, "No está en la app. Antes de construirlo, estas condiciones:", size=13, color=GRIS)
reglas = [("Consentimiento explícito", "de cada persona o de su tutor."),
          ("Menores, protegidos", "sus fotos no salen del teléfono familiar."),
          ("Siempre confirmación humana", "una coincidencia es una pista, no una identificación."),
          ("Falsos positivos", "se miden y se informan antes de cualquier uso."),
          ("Nada automático", "ni fotos, ni biometría, ni ubicación exacta entre teléfonos.")]
for i, (t, c) in enumerate(reglas):
    y = 2.95 + i * 0.62
    caja(s, 7.9, y + 0.1, 0.16, 0.16, fill=MORADO, forma=MSO_SHAPE.OVAL)
    texto(s, 8.2, y, 4.4, 0.6, [[(t + " ", {"bold": True, "size": 13}), (c, {"size": 12.5, "color": GRIS})]],
          interlineado=1.0)
texto(s, 7.85, 6.1, 4.7, 0.75,
      "«Que la tecnología facilite la búsqueda familiar, respetando la identidad y privacidad de cada persona.»",
      size=12.5, color=MORADO, bold=True, interlineado=1.05)
pie(s, 9)
nota(s, f"""
IDEA CENTRAL: primero el problema humano y lo que ya existe; después, con mucho cuidado, la investigación.

QUÉ DECIR: «Rosa registró a su familia en Ayni. Esos datos se quedan en su celular, cifrados; no suben a ningún servidor. Si alguien se pierde, puede publicar “Persona buscada” o “Persona encontrada”, sin nombres, sin fotos y sin datos de menores. ¿Y el reconocimiento facial? Es una línea de investigación. No está en la app y no lo pondremos sin consentimiento, sin proteger a los menores y sin una persona que confirme cada coincidencia.»

ESTADO REAL (commit {COMMIT}):
- Registro familiar: implementado (lib/features/familia); la foto de referencia se guarda dentro de la base local cifrada. Tests de familia y aislamiento pasan.
- Persona buscada/encontrada: implementado (lib/features/busqueda); migración sos_desaparecido con pruebas pgTAP (incluidas en las 104 aserciones).
- Reconocimiento facial: NO hay código. Nivel 4 (propuesta de investigación).

FRASE: «Queremos que la tecnología facilite la búsqueda y coordinación familiar, respetando la identidad y privacidad de cada persona.»

TRANSICIÓN: «Ahora, la parte más experimental. Les pedimos que la escuchen como lo que es: una pregunta de investigación.»
""")

# =============================================================== 10 SONAR
s = nueva(VERDE_OSC)
etiqueta(s, 0.8, 0.6, "IV · Ayni Sonar · investigación", color=VERDE_CLARO)
frase(s, 0.8, 0.95, 6.2, "¿Pueden varios celulares escuchar un edificio?", color=BLANCO, size=32, h=1.2)
# escenario isométrico (formas editables)
ox, oy = 7.0, 1.0
piso = s.shapes.build_freeform(Inches(ox + 3.0), Inches(oy + 1.0))
piso.add_line_segments([(Inches(ox + 5.9), Inches(oy + 2.6)), (Inches(ox + 3.0), Inches(oy + 4.2)),
                        (Inches(ox + 0.1), Inches(oy + 2.6))], close=True)
fp = piso.convert_to_shape()
_sin_estilo(fp)
fp.fill.solid(); fp.fill.fore_color.rgb = VERDE
fp.line.color.rgb = VERDE_CLARO; fp.line.width = Pt(1)
# pared izquierda y derecha
for pts in ([(ox + 0.1, oy + 2.6), (ox + 3.0, oy + 1.0), (ox + 3.0, oy - 0.4), (ox + 0.1, oy + 1.2)],
            [(ox + 3.0, oy + 1.0), (ox + 5.9, oy + 2.6), (ox + 5.9, oy + 1.2), (ox + 3.0, oy - 0.4)]):
    ff = s.shapes.build_freeform(Inches(pts[0][0]), Inches(pts[0][1]))
    ff.add_line_segments([(Inches(a), Inches(b)) for a, b in pts[1:]], close=True)
    sh = ff.convert_to_shape(); _sin_estilo(sh)
    sh.fill.solid(); sh.fill.fore_color.rgb = VERDE_OSC
    sh.line.color.rgb = VERDE_CLARO; sh.line.width = Pt(0.75)
# obstáculo (escombro)
obs = s.shapes.build_freeform(Inches(ox + 3.4), Inches(oy + 2.35))
obs.add_line_segments([(Inches(ox + 4.0), Inches(oy + 2.68)), (Inches(ox + 3.4), Inches(oy + 3.0)),
                       (Inches(ox + 2.8), Inches(oy + 2.68))], close=True)
so = obs.convert_to_shape(); _sin_estilo(so)
so.fill.solid(); so.fill.fore_color.rgb = OCRE; so.line.fill.background()
# celulares y chirps
cels = [(ox + 1.2, oy + 2.45), (ox + 2.9, oy + 1.75), (ox + 4.7, oy + 2.45), (ox + 2.9, oy + 3.35)]
for i, (cx, cy) in enumerate(cels):
    for k in range(1, 3):
        r = 0.22 * k + 0.1
        caja(s, cx - r * 1.3, cy - r * 0.75, r * 2.6, r * 1.5, line=VERDE_CLARO, forma=MSO_SHAPE.OVAL, grosor=0.75)
for (ax, ay) in cels:
    for (bx, by) in cels:
        if (ax, ay) < (bx, by):
            linea(s, ax, ay, bx, by, color=CREMA, grosor=0.75, guiones=True)
for i, (cx, cy) in enumerate(cels):
    caja(s, cx - 0.11, cy - 0.2, 0.22, 0.38, fill=TINTA, line=BLANCO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.2)
    texto(s, cx + 0.15, cy - 0.38, 0.4, 0.3, "ABCD"[i], size=11, color=BLANCO, bold=True)
caja(s, ox + 0.2, oy + 4.45, 5.6, 0.34, fill=OCRE, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.5)
texto(s, ox + 0.2, oy + 4.45, 5.6, 0.34, "Ilustración conceptual · no es un resultado ni una captura",
      size=11, color=BLANCO, bold=True, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
# pasos
pasos = [("Chirps", "cada celular emite y graba sonidos cortos"),
         ("BeepBeep", "distancias entre pares de celulares"),
         ("MDS y SMACOF", "reconstruyen dónde está cada uno"),
         ("Mapa de ecos", "atenuación y posibles obstrucciones")]
for i, (t, c) in enumerate(pasos):
    y = 2.35 + i * 0.66
    texto(s, 0.8, y, 0.4, 0.5, str(i + 1), size=20, color=VERDE_CLARO, bold=True)
    texto(s, 1.25, y, 5.3, 0.6, [[(t + "  ", {"bold": True, "size": 15, "color": BLANCO}),
                                  (c, {"size": 13, "color": VERDE_CLARO})]])
caja(s, 0.8, 5.1, 5.9, 1.65, fill=VERDE, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.06)
texto(s, 1.0, 5.2, 5.6, 1.5,
      [[("Lo que no es: ", {"bold": True, "color": BLANCO, "size": 13}),
        ("un detector de personas bajo escombros. No reemplaza a los equipos de rescate. "
         "Un eco no prueba que haya una persona. La precisión depende del celular, el lugar y la calibración.",
         {"color": VERDE_CLARO, "size": 12.5})],
       [("Hoy: ", {"bold": True, "color": BLANCO, "size": 13}),
        ("solo simulación de un proyecto externo. Cero mediciones físicas.", {"color": VERDE_CLARO, "size": 12.5})]],
      interlineado=1.08, espacio=5)
chip(s, 4.7, 0.57, 4, sobre_oscuro=True)
pie(s, 10, oscuro=True)
nota(s, """
IDEA CENTRAL: Ayni investiga si los celulares que ya tenemos pueden ayudar a ubicarse dentro de un edificio. Es una pregunta abierta, no un producto.

QUÉ DECIR: «Imaginen cuatro celulares en una habitación. Cada uno emite un sonido corto, un chirp, y escucha a los demás. Con el tiempo que tarda el sonido se estiman distancias (el método BeepBeep). Con esas distancias, algoritmos como MDS y SMACOF reconstruyen dónde está cada celular. Y los ecos podrían mostrar obstrucciones. Lo decimos claro: no es un detector de personas, no reemplaza a un rescatista y un eco no prueba que haya alguien.»

ESTADO REAL (docs/ayni-2.0/05-nervi-auditoria.md, §2.3):
- No hay código de sonar en la app Ayni.
- El 8 de noviembre de 2026 se reprodujo en una simulación el proyecto externo «sonar-phones»: las distancias salieron con unos 2 cm de error, pero de los 300 puntos de eco más fuertes solo el 5 % cayó cerca de la «persona» simulada. Por eso el propio análisis concluye que no sirve para afirmar que hay una persona.
- Ese proyecto no tiene licencia: no se puede copiar su código; se reimplementaría desde la literatura publicada.
- Siguiente paso propuesto: laboratorio aparte, 2 o más teléfonos, comparar lo estimado con una cinta métrica.

Si preguntan por los números de la simulación, darlos con esa aclaración. No ponerlos como logro.

FRASE: «Ayni investiga nuevas formas de aprovechar dispositivos cotidianos para ampliar las capacidades de localización en entornos difíciles.»

TRANSICIÓN: «Ahora sí, hablemos de la tecnología que hace posible todo lo anterior.»
""")

# =============================================================== 11 NEARBY
s = nueva()
etiqueta(s, 0.8, 0.6, "V · Tecnología de comunicación")
frase(s, 0.8, 0.95, 11.5, "Cuando no hay Internet, el celular de al lado puede ser el puente.", size=32, h=1.2)
# A -> B
for i, (x, l) in enumerate([(1.6, "Celular A"), (5.6, "Celular B")]):
    caja(s, x, 2.75, 1.25, 2.3, fill=TINTA, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.15)
    caja(s, x + 0.1, 2.9, 1.05, 1.95, fill=VERDE_CLARO if i else ROJO_CLARO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.08)
    texto(s, x + 0.1, 3.2, 1.05, 1.4, "SOS" if i == 0 else "Recibido", size=14, color=ROJO if i == 0 else VERDE,
          bold=True, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
    texto(s, x - 0.3, 5.15, 1.85, 0.35, l, size=14, bold=True, align=PP_ALIGN.CENTER)
linea(s, 3.0, 3.9, 5.45, 3.9, color=VERDE, grosor=3, flecha=True)
texto(s, 3.0, 3.35, 2.5, 0.4, "Nearby · Bluetooth/Wi-Fi", size=12, color=VERDE, bold=True, align=PP_ALIGN.CENTER)
texto(s, 3.0, 4.0, 2.5, 0.4, "un salto, sin Internet", size=12, color=GRIS, align=PP_ALIGN.CENTER)
pasos = [("Descubre", "celulares con Ayni cerca"), ("Conecta", "directo, con permiso del usuario"),
         ("Entrega", "un mensaje y confirma «recibido»")]
for i, (t, c) in enumerate(pasos):
    x = 1.0 + i * 2.35
    caja(s, x, 5.75, 2.2, 0.95, fill=ARENA, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.12)
    texto(s, x + 0.15, 5.8, 1.95, 0.9, [[(t, {"bold": True, "size": 14})], [(c, {"size": 11.5, "color": GRIS})]],
          anchor=MSO_ANCHOR.MIDDLE)
caja(s, 8.4, 2.5, 4.35, 4.2, fill=ROJO_CLARO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.05)
chip(s, 8.7, 2.75, 3)
texto(s, 8.7, 3.25, 3.9, 3.4,
      [[("Qué está probado", {"bold": True, "size": 15, "color": ROJO_OSC})],
       [("El protocolo y la confirmación de recepción, en pruebas simuladas en computadora.", {"size": 13})],
       [("Qué falta", {"bold": True, "size": 15, "color": ROJO_OSC})],
       [("La prueba con dos teléfonos Android reales. Todavía no se hace.", {"size": 13})],
       [("iOS: no verificado.", {"size": 13, "bold": True})]],
      interlineado=1.08, espacio=6)
pie(s, 11)
nota(s, """
IDEA CENTRAL: comunicación directa de un salto entre dos celulares cercanos, sin Internet. Es un prototipo prometedor, no una función probada en la calle.

QUÉ DECIR: «Si no hay Internet, el SOS de Rosa puede pasar al celular de un vecino que esté cerca, por Bluetooth o Wi-Fi directo. Su app confirma “recibido”. Esto está programado y probado en simulación. Lo que falta, y lo decimos claro, es la prueba con dos teléfonos reales. Es lo primero que haríamos en el piloto.»

ESTADO REAL:
- Implementado: ayni_app/lib/core/nearby (paquete nearby_connections, protocolo v1).
- Probado: en host, simulado (pruebas unitarias del protocolo).
- docs/ayni-2.0/prueba-fisica-nearby.md: «Estado: NO EJECUTADA». El emulador no tiene radio Nearby real.
- iOS: no compilado ni probado (requiere macOS). Nearby Connections es una tecnología de Google para Android.

NO DECIR: «Ayni funciona como una red mesh» ni «los mensajes llegan a todo el barrio».

TRANSICIÓN: «¿Y si el vecino que recibe tampoco tiene Internet? Esa es la red mesh, y está en el futuro.»
""")

# =============================================================== 12 ARQUITECTURA
s = nueva()
etiqueta(s, 0.8, 0.6, "V · Tecnología de comunicación")
frase(s, 0.8, 0.95, 11.6, "La resiliencia no depende de una sola conexión.", size=32, h=0.8)
cols = [
    ("A · Con Internet", VERDE, 1,
     ["App Flutter (Android)", "Supabase: cuentas y autenticación", "PostgreSQL con RLS: cada quien ve solo lo suyo",
      "Sincronización de cambios"]),
    ("B · Sin Internet", OCRE, 1,
     ["SQLite cifrado en el celular", "Cola de operaciones pendientes", "Directorio y recursos guardados",
      "Al volver la señal: sincroniza sin duplicar"]),
    ("C · Entre teléfonos", ROJO, 3,
     ["Nearby: descubrir y conectar", "Mensajes entre celulares compatibles", "Un salto: A → B",
      "Sin prueba física todavía"]),
]
for i, (t, col, nv, items) in enumerate(cols):
    x = 0.8 + i * 3.0
    caja(s, x, 1.95, 2.8, 3.55, fill=BLANCO, line=GRIS_CLARO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.05)
    caja(s, x, 1.95, 2.8, 0.1, fill=col)
    texto(s, x + 0.2, 2.15, 2.5, 0.4, t, size=16, color=col, bold=True)
    texto(s, x + 0.2, 2.65, 2.45, 2.2, [[("·  " + it, {"size": 12.5})] for it in items], interlineado=1.05, espacio=5)
    chip(s, x + 0.2, 4.95, nv, w=2.45)
# Mesh futuro
caja(s, 9.95, 1.95, 2.6, 4.75, fill=ARENA, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.05)
texto(s, 10.15, 2.1, 2.3, 0.7, "Futuro: red mesh multisalto", size=15, color=TINTA, bold=True, interlineado=1.0)
for i, l in enumerate("ABCD"):
    y = 2.85 + i * 0.65
    caja(s, 10.85, y, 0.5, 0.5, line=GRIS, forma=MSO_SHAPE.OVAL, grosor=1.5)
    texto(s, 10.85, y, 0.5, 0.5, l, size=13, color=GRIS, bold=True, align=PP_ALIGN.CENTER, anchor=MSO_ANCHOR.MIDDLE)
    if i < 3:
        linea(s, 11.1, y + 0.52, 11.1, y + 0.63, color=GRIS, grosor=1.5, guiones=True)
texto(s, 10.15, 5.45, 2.3, 0.6, "Diseñada, no conectada. Requiere 3+ teléfonos reales.", size=11, color=GRIS)
chip(s, 10.15, 6.15, 5, w=1.85)
caja(s, 0.8, 5.75, 8.8, 0.95, fill=VERDE_CLARO, forma=MSO_SHAPE.ROUNDED_RECTANGLE, radio=0.12)
texto(s, 1.05, 5.75, 8.4, 0.95,
      "«La resiliencia digital no consiste en depender de una sola conexión, sino en preparar alternativas "
      "para cuando esa conexión falle.»", size=14, color=VERDE_OSC, bold=True, anchor=MSO_ANCHOR.MIDDLE,
      interlineado=1.05)
pie(s, 12)
nota(s, f"""
IDEA CENTRAL: tres caminos para que la información llegue, y un cuarto que todavía es visión.

QUÉ DECIR: «Con Internet, Ayni usa Supabase y PostgreSQL con reglas de seguridad por fila: cada persona ve solo lo que le corresponde. Sin Internet, todo se guarda cifrado en el celular y espera en una cola. Entre teléfonos, Nearby permite un salto directo. La red mesh, en la que un mensaje salta de celular en celular hasta llegar lejos, está diseñada en el código pero apagada: no la vamos a anunciar sin probarla con tres o más teléfonos reales.»

ESTADO REAL (commit {COMMIT}):
- A: pruebas de integración con Supabase local (16 de 16) y 104 aserciones pgTAP de permisos y migraciones. No hay servidor de producción en esta presentación.
- B: SQLite3MultipleCiphers (pubspec.yaml); prueba «cola offline → reconexión → sin duplicados».
- C: Nearby v1 simulado; prueba física no ejecutada.
- Mesh: ayni_app/lib/core/nearby/mesh_relay_engine.dart dice textualmente «No está implementada ni conectada»; la única implementación es MeshRelayDeshabilitado, que nunca retransmite.
- Nervi (red de rescate) es una línea de trabajo documentada en docs/ayni-2.0/05-nervi-auditoria.md; no está integrada en la app.

TRANSICIÓN: «¿Cómo sabemos que lo que dijimos es cierto? Esta es la evidencia, y también lo que falta.»
""")

# =============================================================== 13 EVIDENCIAS
s = nueva()
etiqueta(s, 0.8, 0.6, "Viabilidad")
frase(s, 0.8, 0.95, 6.3, "Lo que está probado, y lo que todavía no.", size=30, h=1.1)
texto(s, 0.8, 2.1, 6.0, 0.6,
      f"Pruebas ejecutadas el {FECHA} sobre el commit {COMMIT}. Análisis estático: 0 problemas.",
      size=12.5, color=GRIS)
cd = CategoryChartData()
cd.categories = ["Pruebas de la app", "Integración con\nSupabase local", "Base de datos\n(pgTAP)"]
cd.add_series("Pasan", (421, 16, 104))
cd.add_series("Omitidas", (16, 0, 0))
cd.add_series("Fallan", (0, 0, 0))
gf = s.shapes.add_chart(XL_CHART_TYPE.BAR_STACKED_100, Inches(0.8), Inches(2.6), Inches(6.0), Inches(2.9), cd)
ch = gf.chart
ch.has_legend = True
ch.legend.position = XL_LEGEND_POSITION.BOTTOM
ch.legend.include_in_layout = False
ch.legend.font.size = Pt(11)
ch.legend.font.name = FONT
ch.font.name = FONT
ch.font.size = Pt(11)
ch.font.color.rgb = TINTA
for ser, col in zip(ch.plots[0].series, (VERDE, OCRE, ROJO)):
    ser.format.fill.solid()
    ser.format.fill.fore_color.rgb = col
pl = ch.plots[0]
pl.gap_width = 60
pl.has_data_labels = True
pl.data_labels.font.size = Pt(11)
pl.data_labels.font.bold = True
pl.data_labels.font.color.rgb = BLANCO
pl.data_labels.number_format = '0;;;'
pl.data_labels.number_format_is_linked = False
ch.plots[0].series[1].data_labels.show_value = False
ch.value_axis.visible = False
ch.value_axis.has_major_gridlines = False
ch.category_axis.tick_labels.font.size = Pt(11)
ch.category_axis.format.line.fill.background()
ch.category_axis.reverse_order = True
texto(s, 0.8, 5.6, 6.0, 1.3,
      [[("Omitidas: ", {"bold": True, "size": 12}),
        ("son las 16 pruebas de integración; se ejecutan aparte, con Supabase local, y ahí pasan 16 de 16.",
         {"size": 12, "color": GRIS})],
       [("Un fallo anterior se corrigió y está documentado: ", {"bold": True, "size": 12}),
        ("2 pruebas del SOS fallaron en el commit a7d38b2 y pasan desde 9931e7b.", {"size": 12, "color": GRIS})]],
      interlineado=1.05, espacio=4)
# tabla de niveles
filas = [("Servicios, avales, favores, mapa", 1), ("SOS: guardado, servidor, «voy en camino»", 1),
         ("Base cifrada, cola y sincronización", 1), ("Registro familiar y búsqueda de personas", 1),
         ("Llamar, WhatsApp, SMS y QR en teléfono real", 2), ("Nearby entre dos celulares", 3),
         ("Reconocimiento facial · Ayni Sonar", 4), ("Red mesh multisalto · iOS", 5)]
tb = s.shapes.add_table(len(filas) + 1, 2, Inches(7.2), Inches(1.0), Inches(5.55), Inches(0.42 * (len(filas) + 1))).table
tb.columns[0].width = Inches(3.35)
tb.columns[1].width = Inches(2.2)
for j, t in enumerate(("Función", "Estado")):
    c = tb.cell(0, j)
    c.fill.solid(); c.fill.fore_color.rgb = TINTA
    c.text_frame.text = t
    r = c.text_frame.paragraphs[0].runs[0]
    r.font.name = FONT; r.font.size = Pt(11.5); r.font.bold = True; r.font.color.rgb = BLANCO
for i, (f, nv) in enumerate(filas, start=1):
    t, fg, bgc = NIVEL[nv]
    for j, val in enumerate((f, t)):
        c = tb.cell(i, j)
        c.fill.solid(); c.fill.fore_color.rgb = BLANCO if j == 0 else bgc
        c.text_frame.text = val
        c.margin_left = Inches(0.1); c.margin_top = Inches(0.04); c.margin_bottom = Inches(0.04)
        c.vertical_anchor = MSO_ANCHOR.MIDDLE
        r = c.text_frame.paragraphs[0].runs[0]
        r.font.name = FONT; r.font.size = Pt(11); r.font.color.rgb = TINTA if j == 0 else fg
        r.font.bold = j == 1
texto(s, 7.2, 5.0, 5.55, 1.8,
      [[("Limitaciones que reconocemos", {"bold": True, "size": 14})],
       [("Sin usuarios reales ni piloto todavía. Sin servidor de producción. "
         "Probado en emulador Android; ningún teléfono físico ha completado las pruebas.",
         {"size": 12, "color": GRIS})]],
      interlineado=1.08, espacio=4)
pie(s, 13)
nota(s, f"""
IDEA CENTRAL: viabilidad demostrada en lo esencial y honestidad sobre lo que falta. Esta diapositiva genera confianza precisamente porque muestra límites.

QUÉ DECIR: «Todo lo que mostramos de servicios, favores y SOS pasa sus pruebas automáticas hoy: 421 pruebas de la app, 16 de integración con la base de datos y 104 comprobaciones de seguridad en la base. No escondemos que hubo un fallo: dos pruebas del SOS fallaron y se corrigieron. Y lo que no está probado lo marcamos así: Nearby en teléfonos reales, reconocimiento facial, sonar, mesh e iOS.»

CÓMO SE OBTUVIERON LAS CIFRAS (commit {COMMIT}, {FECHA}, rama integracion/v4-controlada):
- flutter analyze: «No issues found!».
- flutter test --reporter json: 421 pasan, 0 fallan, 16 omitidas (código de salida 0).
- flutter test test/integration --dart-define-from-file=env/local.json: 16 pasan, 0 fallan.
- supabase/tests/validar_migraciones_limpias.sh: 104 aserciones, 0 fallos, «VALIDACIÓN OK».
El gráfico es editable: clic derecho → Editar datos.

PREGUNTA PROBABLE: «¿Las 16 omitidas son fallos escondidos?» Respuesta: no; son pruebas marcadas para ejecutarse solo con servicios externos (Supabase local) y se ejecutan en la suite de integración.

TRANSICIÓN: «Con esta base, ¿qué podría cambiar en un barrio del Perú?»
""")

# =============================================================== 14 IMPACTO Y PILOTO
s = nueva()
etiqueta(s, 0.8, 0.6, "VI · Impacto en el Perú")
frase(s, 0.8, 0.95, 11.5, "Un barrio, doce semanas, resultados medibles.", size=32, h=0.8)
grupos = ["Vecinos y familias", "Adultos mayores", "Trabajadores independientes", "Zonas con señal intermitente",
          "Municipalidades", "Instituciones de apoyo", "Empresas con responsabilidad social"]
texto(s, 0.8, 1.85, 4.0, 0.3, "A QUIÉN SIRVE", size=10.5, color=GRIS, bold=True)
for i, g in enumerate(grupos):
    y = 2.2 + i * 0.5
    caja(s, 0.8, y + 0.12, 0.14, 0.14, fill=VERDE if i < 4 else OCRE, forma=MSO_SHAPE.OVAL)
    texto(s, 1.1, y, 3.4, 0.45, g, size=13.5, anchor=MSO_ANCHOR.TOP)
texto(s, 0.8, 5.72, 3.7, 0.3, "Verde: usan la app. Ocre: aliados.", size=10.5, color=GRIS)
texto(s, 0.8, 6.05, 3.75, 0.9,
      [[("14,3 %", {"bold": True, "size": 12, "color": TINTA}), (" de la población tiene 60 años o más; ", {"size": 11, "color": GRIS}),
        ("64,5 %", {"bold": True, "size": 12, "color": TINTA}), (" de los hogares tiene Internet. INEI, 2026.", {"size": 11, "color": GRIS})]],
      interlineado=1.05)
# línea de tiempo
fases = [("Sem. 1–2", "Preparar", "Consentimientos, línea base y prueba Nearby con teléfonos reales."),
         ("Sem. 3–8", "Operar", "Servicios y favores en uso diario, con soporte en el barrio."),
         ("Sem. 9–10", "Simulacro", "Ejercicio de emergencia coordinado con la municipalidad."),
         ("Sem. 11–12", "Evaluar", "Informe público con resultados, fallos y decisiones.")]
texto(s, 4.75, 1.85, 4.0, 0.3, "PILOTO PROPUESTO", size=10.5, color=GRIS, bold=True)
for i, (sem, t, c) in enumerate(fases):
    x = 4.75 + i * 2.05
    caja(s, x, 2.2, 1.9, 0.08, fill=VERDE if i != 2 else ROJO)
    texto(s, x, 2.38, 1.9, 0.3, sem, size=11, color=GRIS, bold=True)
    texto(s, x, 2.68, 1.9, 1.6, [[(t, {"bold": True, "size": 15})], [(c, {"size": 11.5, "color": GRIS})]],
          interlineado=1.05, espacio=2)
# indicadores
texto(s, 4.75, 4.3, 8, 0.3, "QUÉ MEDIREMOS (la meta de cada indicador se fija con el aliado)", size=10.5,
      color=GRIS, bold=True)
ind = [("Tiempo para encontrar un servicio", "Distancia aproximada al servicio contratado"),
       ("Pedidos de ayuda respondidos", "Porcentaje de favores completados"),
       ("Funciones que operan sin Internet", "Tiempo de sincronización al volver la señal"),
       ("Satisfacción y accesibilidad", "Entrega de mensajes Nearby, medida en físico")]
for i, (a, b) in enumerate(ind):
    y = 4.65 + i * 0.55
    caja(s, 4.75, y, 8.0, 0.47, fill=BLANCO if i % 2 == 0 else ARENA)
    texto(s, 4.95, y, 3.9, 0.47, a, size=12.5, anchor=MSO_ANCHOR.MIDDLE)
    texto(s, 8.85, y, 3.9, 0.47, b, size=12.5, anchor=MSO_ANCHOR.MIDDLE)
pie(s, 14)
nota(s, """
IDEA CENTRAL: no prometemos impacto; proponemos medirlo. El piloto es pequeño, acotado y con indicadores claros.

QUÉ DECIR: «Ayni no viene a resolver todos los problemas del Perú. Proponemos algo concreto: un barrio, doce semanas. Primero preparamos: consentimientos, una medición inicial y, por fin, la prueba con teléfonos reales. Luego el barrio usa Ayni en su vida diaria. En la semana nueve hacemos un simulacro con la municipalidad. Y al final publicamos un informe con lo que funcionó y lo que no.»

CIFRAS DE CONTEXTO (INEI, 2026; fuentes en AYNI_2_0_Evidencias.md): 14,3 % de la población tiene 60 años o más (Situación de la Población Adulta Mayor, I trimestre 2026) y 64,5 % de los hogares tiene Internet (II trimestre 2026). Por eso importan la letra grande y el modo sin Internet.

CIFRAS DEL PILOTO: ninguna meta inventada. No hay usuarios, vidas salvadas ni ahorros estimados. Cada indicador tiene su forma de medirse, y las metas se acuerdan con el aliado antes de empezar, a partir de la línea base de las semanas 1 y 2.

POSIBLE OBJECIÓN (sector público): «¿Y los datos personales?». Respuesta: la app guarda la familia solo en el celular, muestra ubicación aproximada y los permisos se comprueban en la base de datos. Para el piloto pediríamos además una revisión según la Ley N.° 29733 de Protección de Datos Personales.

TRANSICIÓN: «Para hacerlo realidad necesitamos aliados.»
""")

# =============================================================== 15 CIERRE
s = nueva(VERDE_OSC)
caja(s, 0, 0, 5.2, H, fill=VERDE)
etiqueta(s, 0.7, 0.85, "Lo que pedimos", color=VERDE_CLARO)
pedidos = [("Un barrio piloto", "y el respaldo de su municipalidad."),
           ("Acompañamiento técnico", "de instituciones de emergencia y defensa civil para el simulacro."),
           ("Recursos para validar", "teléfonos de prueba, un servidor y una revisión legal de datos.")]
for i, (t, c) in enumerate(pedidos):
    y = 1.45 + i * 1.35
    texto(s, 0.7, y, 0.6, 0.7, str(i + 1), size=36, color=VERDE_CLARO, bold=True)
    texto(s, 1.35, y + 0.08, 3.6, 1.2, [[(t, {"bold": True, "size": 17, "color": BLANCO})],
                                        [(c, {"size": 13, "color": VERDE_CLARO})]], interlineado=1.05)
texto(s, 0.7, 5.6, 4.2, 1.1, "A cambio: una app funcional, un piloto medido y un informe público con resultados.",
      size=13.5, color=BLANCO, interlineado=1.1)
texto(s, 5.9, 0.8, 6.9, 3.55, "AYNI: de vecinos conectados a comunidades preparadas.", size=46, color=BLANCO, bold=True,
      interlineado=1.0, anchor=MSO_ANCHOR.BOTTOM)
caja(s, 5.9, 4.6, 1.2, 0.06, fill=ROJO)
texto(s, 5.9, 4.85, 6.6, 1.0,
      "Hoy por ti, mañana por mí: la reciprocidad de siempre, con herramientas para cuando más se necesita.",
      size=16, color=VERDE_CLARO, interlineado=1.15)
pie(s, 15, oscuro=True)
nota(s, """
IDEA CENTRAL: una solicitud concreta y un cierre emocional.

QUÉ DECIR: «Les pedimos tres cosas: un barrio y una municipalidad dispuestos a probar; el acompañamiento de quienes saben de emergencias para hacer bien el simulacro; y recursos para validar: teléfonos de prueba, un servidor y una revisión legal. A cambio les damos una app que ya funciona, un piloto medido y un informe público. Rosa encontró a su electricista y pidió prestada una escalera. Queremos que, el día que lo necesite, su barrio también sepa organizarse. AYNI: de vecinos conectados a comunidades preparadas.»

NO MOSTRAR: logos institucionales. No existe hoy ninguna alianza firmada; mencionar instituciones solo como tipo de aliado buscado.

CONTACTO: agregar el del equipo antes de presentar (no estaba disponible al generar la presentación).

CIERRE: quedarse en silencio dos segundos después de la frase final.
""")

# ---------------------------------------------------------------- guardar y renderizar
prs.save(SALIDA)
print("PPTX:", SALIDA, "·", len(prs.slides), "diapositivas")

if "--solo-pptx" not in sys.argv:
    build = os.path.join(AQUI, ".build")
    os.makedirs(build, exist_ok=True)
    subprocess.run(["soffice", "--headless", "--convert-to", "pdf", "--outdir", build, SALIDA],
                   check=True, capture_output=True)
    pdf = os.path.join(AQUI, "AYNI_2_0_Pitch_Estrategico.pdf")
    shutil.move(os.path.join(build, "AYNI_2_0_Pitch_Estrategico.pdf"), pdf)
    print("PDF:", pdf)
    render = os.path.join(AQUI, "render")
    os.makedirs(render, exist_ok=True)
    for f in os.listdir(render):
        if f.startswith("estrategico-"):
            os.remove(os.path.join(render, f))
    subprocess.run(["pdftoppm", "-r", "80", "-png", pdf, os.path.join(render, "estrategico")], check=True)
    print("Render:", render)
