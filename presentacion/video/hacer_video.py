#!/usr/bin/env python3
"""Monta presentacion/video/ayni-demo.mp4 a partir de:

- capturas/*.mp4 y *.png  -> grabaciones reales del emulador (datos de demostración)
- ../ppt/AYNI_2_0_Pitch_Estrategico.pdf -> diapositivas 1, 6 y 15
- narracion/*.mp3 + *.srt -> voz sintética Edge TTS es-PE (se genera si falta)

Requisitos: ffmpeg/ffprobe, pdftoppm, Pillow, edge-tts (solo si falta la narración)
y la fuente Figtree instalada.

Uso:  python hacer_video.py            (usa la narración guardada)
      python hacer_video.py --voz      (regenera la narración con Edge TTS)
"""
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

AQUI = Path(__file__).resolve().parent
CAPT = AQUI / 'capturas'
NARR = AQUI / 'narracion'
PDF = AQUI.parent / 'ppt' / 'AYNI_2_0_Pitch_Estrategico.pdf'
SALIDA = AQUI / 'ayni-demo.mp4'
SRT = AQUI / 'subtitulos.srt'

VOZ = 'es-PE-CamilaNeural'
RITMO = '+5%'
W, H, FPS = 1920, 1080, 30
CREMA, VERDE, VERDE_OSC, ROJO, TINTA, GRIS = '#FAF7F2', '#0D6B5E', '#0A4A41', '#C62F1B', '#1E2A28', '#5B6664'
FUENTES = Path.home() / '.local/share/fonts/figtree'

# Cada sección: texto narrado + qué se ve. 'tramos' = (captura, inicio s, fin s).
SECCIONES = [
    dict(id='01_problema', diapo=6, texto=(
        'Después de un sismo o un huaico, el barrio puede quedarse sin luz, sin teléfono y sin internet. '
        'Así pasó en Pisco, en 2007. En esas horas, lo más difícil es saber a quién pedir ayuda '
        'y quién la necesita.')),
    dict(id='02_que_es', diapo=1, texto=(
        'Ayni es una app vecinal para Android. Sirve para encontrar servicios del barrio, pedir y ofrecer '
        'favores y, en una emergencia, pedir ayuda con un SOS. Está pensada para seguir funcionando cuando '
        'falla la señal. Hoy es un prototipo probado en emulador.')),
    dict(id='03_dia_normal', etiqueta='UN DÍA NORMAL', color=VERDE,
         titulo='Servicios y favores del barrio',
         bajada='Busca un electricista, mira qué piden y ofrecen tus vecinos y encuéntralos en el mapa.',
         tramos=[('dia_normal', 0, 3.5), ('dia_normal', 6, 15.5), ('dia_normal', 21, 30.5),
                 ('dia_normal', 34, 44)],
         texto=('Así se ve un día normal. Rosa, una vecina de Miraflores, busca un electricista entre los '
                'servicios del barrio. En Favores ve lo que piden y ofrecen sus vecinos. Y en el mapa '
                'encuentra todo lo que tiene cerca.')),
    dict(id='04_sin_internet', etiqueta='SIN INTERNET', color=VERDE,
         titulo='Se guarda y se envía solo',
         bajada='Publicar en tres pasos, con frases listas. Sin señal, queda en una cola cifrada en el teléfono.',
         tramos=[('sin_internet', 0, 5), ('sin_internet', 6, 9.5), ('sin_internet', 10, 13.5),
                 ('sin_internet', 14, 21), ('sin_internet', 26, 31), ('sin_internet', 33, 37.9)],
         texto=('Ahora, sin internet. Rosa pide un taladro prestado con el asistente de Publicar: tres pasos '
                'y frases ya escritas. Sin señal, la app lo guarda en una cola cifrada dentro del teléfono. '
                'Cuando vuelve la conexión, se envía solo.')),
    dict(id='05_emergencia_sos', etiqueta='EMERGENCIA', color=ROJO,
         titulo='SOS en dos pasos',
         bajada='La moderación declara la emergencia. Mantén 3 segundos, elige qué pasa y aún tienes 5 segundos para cancelar.',
         tramos=[('declarar', 0, 3), ('declarar', 5, 8), ('declarar', 18, 22), ('declarar', 30, 33),
                 ('sos', 5, 12.5), ('sos', 13, 16), ('sos', 17, 21.5), ('sos', 22, 24), ('sos', 26, 30.5)],
         texto=('Llega un sismo. Una moderadora del barrio declara la emergencia y la app cambia a modo '
                'emergencia. Para pedir ayuda, Rosa mantiene presionado el botón SOS tres segundos y elige '
                'qué pasa. Todavía tiene cinco segundos para cancelar. Después ve el estado de su pedido.')),
    dict(id='06_emergencia_vecinos', etiqueta='EMERGENCIA', color=ROJO,
         titulo='Vecinos que se organizan',
         bajada='Tablero de ayuda, «Voy en camino», recursos compartidos y números oficiales sin internet.',
         tramos=[('sos', 43, 46), ('sos', 49.2, 53), ('sos', 54, 54.85, 2.5), ('emergencia', 68, 70),
                 ('emergencia', 72, 73.5), ('emergencia', 75, 77), ('emergencia', 83, 85),
                 ('emergencia', 92, 94.5), ('emergencia', 104, 110.5)],
         texto=('En el tablero de ayuda, los vecinos ven los pedidos y pueden avisar: voy en camino. Si la '
                'conexión falla, el aviso queda guardado y se envía después. También pueden ofrecer '
                'recursos, como agua, y consultar un directorio de números oficiales que funciona sin internet.')),
    dict(id='07_familia', etiqueta='MI FAMILIA', color=VERDE,
         titulo='Si alguien se pierde',
         bajada='Datos cifrados y solo en el celular. «Se perdió» crea un aviso y tú eliges qué se publica.',
         tramos=[('familia', 3, 9), ('familia', 11, 14.5), ('familia', 17, 19.5), ('familia', 24, 27),
                 ('familia', 32.5, 34.9), ('familia_fin.png', 0, 3)],
         texto=('En Mi familia, Rosa guarda los datos de sus familiares, cifrados y solo en su celular. '
                'Si alguien se pierde, el botón Se perdió crea un aviso de persona desaparecida, y ella '
                'decide qué datos ven los vecinos.')),
    dict(id='08_cierre', diapo=15, texto=(
        'Cada pantalla tiene un botón para escucharla. La app usa letra grande y tiene etiquetas para '
        'lectores de pantalla como TalkBack, pero aún falta probarla con usuarios reales. La red directa '
        'entre celulares cercanos todavía está en prueba. Nuestro siguiente paso es un piloto con un '
        'barrio real. Ayni: de vecinos conectados a comunidades preparadas.')),
]


def sh(*a, **k):
    return subprocess.run([str(x) for x in a], check=True, **k)


def duracion(p):
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(p)],
                       capture_output=True, text=True, check=True)
    return float(r.stdout.strip())


def fuente(peso, tam):
    return ImageFont.truetype(str(FUENTES / f'Figtree-{peso}.ttf'), tam)


def envolver(draw, texto, f, ancho):
    lineas, actual = [], ''
    for palabra in texto.split():
        prueba = (actual + ' ' + palabra).strip()
        if draw.textlength(prueba, font=f) <= ancho:
            actual = prueba
        else:
            lineas.append(actual)
            actual = palabra
    return lineas + [actual]


def fondo_app(s, destino):
    img = Image.new('RGB', (W, H), CREMA)
    d = ImageDraw.Draw(img)
    x, ancho = 130, 1000
    d.rectangle([0, 0, 18, H], fill=s['color'])
    d.text((x, 150), s['etiqueta'], font=fuente('Bold', 30), fill=s['color'])
    y = 205
    for l in envolver(d, s['titulo'], fuente('Bold', 76), ancho):
        d.text((x, y), l, font=fuente('Bold', 76), fill=TINTA)
        y += 90
    y += 25
    for l in envolver(d, s['bajada'], fuente('Regular', 38), ancho):
        d.text((x, y), l, font=fuente('Regular', 38), fill=GRIS)
        y += 52
    chip = 'Grabación real · emulador Android · datos de demostración'
    f = fuente('SemiBold', 24)
    cw = d.textlength(chip, font=f)
    d.rounded_rectangle([x, 640, x + cw + 44, 690], radius=25, fill='#E8EFEC')
    d.text((x + 22, 650), chip, font=f, fill=VERDE_OSC)
    # marco del teléfono (la grabación se superpone en x=1380, y=40, 440x980)
    d.rounded_rectangle([1380 - 14, 40 - 14, 1380 + 440 + 14, 40 + 980 + 14], radius=46, fill=VERDE_OSC)
    img.save(destino)


def narracion(regenerar):
    NARR.mkdir(exist_ok=True)
    for s in SECCIONES:
        mp3, srt = NARR / f"{s['id']}.mp3", NARR / f"{s['id']}.srt"
        if regenerar or not mp3.exists():
            sh(sys.executable, '-m', 'edge_tts', '--voice', VOZ, f'--rate={RITMO}', '--text', s['texto'],
               '--write-media', mp3, '--write-subtitles', srt)


def t_srt(seg):
    h, r = divmod(seg, 3600)
    m, s = divmod(r, 60)
    return f'{int(h):02d}:{int(m):02d}:{s:06.3f}'.replace('.', ',')


def leer_srt(p):
    cues = []
    for bloque in p.read_text(encoding='utf-8').strip().split('\n\n'):
        l = bloque.strip().splitlines()
        a, b = re.findall(r'(\d+):(\d+):(\d+)[,.](\d+)', l[1])
        f = lambda t: int(t[0]) * 3600 + int(t[1]) * 60 + int(t[2]) + int(t[3]) / 1000
        cues.append((f(a), f(b), ' '.join(l[2:])))
    return cues


def partir(cues, maximo=78):
    """Divide frases largas en trozos (por comas o dos puntos), con tiempo proporcional."""
    out = []
    for a, b, t in cues:
        if len(t) <= maximo:
            out.append((a, b, t))
            continue
        trozos, actual = [], ''
        for p in re.split(r'(?<=[,:])\s+', t):
            if actual and len(actual) + len(p) + 1 > maximo:
                trozos.append(actual)
                actual = p
            else:
                actual = (actual + ' ' + p).strip()
        trozos.append(actual)
        total, t0 = sum(len(x) for x in trozos), a
        for x in trozos:
            t1 = t0 + (b - a) * len(x) / total
            out.append((t0, t1, x))
            t0 = t1
    return out


def tramo_mp4(clip, ini, fin, destino, congelar=0.0):
    origen = CAPT / (clip if '.' in clip else clip + '.mp4')
    if origen.suffix == '.png':
        sh('ffmpeg', '-v', 'error', '-y', '-loop', '1', '-t', fin - ini, '-i', origen,
           '-vf', f'scale=440:980,fps={FPS},format=yuv420p', '-c:v', 'libx264', '-crf', '18', destino)
        return
    # screenrecord graba a cuadros variables: se recorta con trim (exacto) y luego se fija a 30 fps.
    vf = (f'fps={FPS},trim=start={ini}:end={fin},setpts=PTS-STARTPTS,'
          f'scale=440:980,format=yuv420p')
    if congelar:
        vf += f',tpad=stop_mode=clone:stop_duration={congelar}'
    sh('ffmpeg', '-v', 'error', '-y', '-i', origen, '-an', '-vf', vf,
       '-c:v', 'libx264', '-crf', '18', destino)


def seccion(s, tmp, inicio):
    voz = NARR / f"{s['id']}.mp3"
    a = duracion(voz)
    lead, cola = 0.5, 0.9
    objetivo = lead + a + cola
    out = tmp / f"{s['id']}.mp4"
    if 'diapo' in s:
        png = tmp / f"diapo-{s['diapo']}.png"
        if not png.exists():
            sh('pdftoppm', '-png', '-r', '144', '-f', s['diapo'], '-l', s['diapo'], '-singlefile', PDF, png.with_suffix(''))
        sh('ffmpeg', '-v', 'error', '-y', '-loop', '1', '-i', png, '-i', voz,
           '-filter_complex', f'[0]scale={W}:{H},fps={FPS},format=yuv420p,trim=duration={objetivo:.3f},'
           f"zoompan=z='min(1+0.0004*on,1.06)':d=1:s={W}x{H}:fps={FPS},"
           f'fade=in:d=0.4,fade=out:st={objetivo - 0.4:.3f}:d=0.4[v];'
           f'[1]adelay={int(lead * 1000)}|{int(lead * 1000)},apad,atrim=duration={objetivo:.3f}[a]',
           '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-crf', '18', '-r', FPS,
           '-c:a', 'aac', '-b:a', '160k', '-ar', '48000', '-ac', '2', out)
    else:
        piezas = []
        for i, tr in enumerate(s['tramos']):
            p = tmp / f"{s['id']}_{i}.mp4"
            tramo_mp4(tr[0], tr[1], tr[2], p, tr[3] if len(tr) > 3 else 0.0)
            piezas.append(p)
        lista = tmp / f"{s['id']}.txt"
        lista.write_text(''.join(f"file '{p}'\n" for p in piezas))
        crudo = tmp / f"{s['id']}_crudo.mp4"
        sh('ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lista, '-c', 'copy', crudo)
        f = duracion(crudo)
        vel = min(max(f / objetivo, 1.0), 2.0)
        objetivo = max(objetivo, f / vel)
        fondo = tmp / f"{s['id']}_fondo.png"
        fondo_app(s, fondo)
        # Primero se acelera la grabación en un archivo aparte (dentro de un filtro con varias
        # entradas, overlay alargaba la sección); luego se congela su último cuadro si falta.
        rapido = tmp / f"{s['id']}_rapido.mp4"
        sh('ffmpeg', '-v', 'error', '-y', '-i', crudo, '-an', '-vf',
           f'setpts=PTS/{vel:.4f},fps={FPS},tpad=stop_mode=clone:stop_duration=5',
           '-t', f'{objetivo:.3f}', '-c:v', 'libx264', '-crf', '16', rapido)
        sh('ffmpeg', '-v', 'error', '-y', '-loop', '1', '-framerate', FPS, '-i', fondo, '-i', rapido, '-i', voz,
           '-filter_complex',
           f'[0]format=yuv420p[bg];[bg][1]overlay=1380:40:shortest=1,'
           f'trim=duration={objetivo:.3f},fade=in:d=0.3,fade=out:st={objetivo - 0.3:.3f}:d=0.3[v];'
           f'[2]adelay={int(lead * 1000)}|{int(lead * 1000)},apad,atrim=duration={objetivo:.3f}[a]',
           '-map', '[v]', '-map', '[a]', '-c:v', 'libx264', '-crf', '18', '-r', FPS, '-t', f'{objetivo:.3f}',
           '-c:a', 'aac', '-b:a', '160k', '-ar', '48000', '-ac', '2', out)
    d = duracion(out)
    cues = [(inicio + lead + a0, inicio + lead + b0, t) for a0, b0, t in
            partir(leer_srt(NARR / f"{s['id']}.srt"))]
    estilo = 'Diapo' if 'diapo' in s else 'App'
    return out, d, [(a0, b0, t, estilo) for a0, b0, t in cues]


def ass(cues, destino):
    cab = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {W}
PlayResY: {H}
WrapStyle: 0

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: App,Figtree SemiBold,40,&H00FFFFFF,&H00FFFFFF,&H00283A36,&H20283A36,0,0,0,0,100,100,0,0,3,14,0,1,130,840,90,1
Style: Diapo,Figtree SemiBold,40,&H00FFFFFF,&H00FFFFFF,&H00283A36,&H20283A36,0,0,0,0,100,100,0,0,3,14,0,2,260,260,70,1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    t = lambda x: f'{int(x // 3600)}:{int(x % 3600 // 60):02d}:{x % 60:05.2f}'
    filas = [f'Dialogue: 0,{t(a)},{t(b)},{e},,0,0,0,,{x}' for a, b, x, e in cues]
    destino.write_text(cab + '\n'.join(filas) + '\n', encoding='utf-8')


def main():
    narracion('--voz' in sys.argv)
    tmp = Path(tempfile.mkdtemp(prefix='ayni_video_'))
    try:
        piezas, cues, t = [], [], 0.0
        for s in SECCIONES:
            out, d, c = seccion(s, tmp, t)
            piezas.append(out)
            cues += c
            print(f"{s['id']}: {d:5.1f} s")
            t += d
        lista = tmp / 'todo.txt'
        lista.write_text(''.join(f"file '{p}'\n" for p in piezas))
        unido = tmp / 'unido.mp4'
        sh('ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', lista, '-c', 'copy', unido)
        subs = tmp / 'subs.ass'
        ass(cues, subs)
        sh('ffmpeg', '-v', 'error', '-y', '-i', unido, '-vf', f"subtitles={subs}:fontsdir={FUENTES}",
           '-c:v', 'libx264', '-crf', '20', '-preset', 'slow', '-pix_fmt', 'yuv420p', '-movflags', '+faststart',
           '-c:a', 'copy', SALIDA)
        SRT.write_text('\n'.join(f'{i}\n{t_srt(a)} --> {t_srt(b)}\n{x}\n' for i, (a, b, x, _) in
                                 enumerate(cues, 1)), encoding='utf-8')
        print(json.dumps({'video': str(SALIDA), 'duracion_s': round(duracion(SALIDA), 1), 'subtitulos': len(cues)}))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main()
