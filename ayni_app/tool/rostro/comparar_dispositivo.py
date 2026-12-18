"""Compara los vectores del celular (ML Kit + LiteRT) con los de face-api.

Uso: python3 comparar_dispositivo.py build/rostro_dispositivo.log \
         <trabajo>/referencia_faceapi.json

El recorte del celular sale de los puntos de ML Kit y el de face-api de su
detector de 68 puntos, así que los vectores no son idénticos: lo que importa
es que las distancias entre pares (misma persona / otra persona) se parezcan.
"""
import itertools
import json
import math
import re
import sys

log, ref = sys.argv[1], sys.argv[2]
cel = {}
for linea in open(log, encoding="utf-8"):
    m = re.search(r"RESULTADO (\{.*\})\s*$", linea)
    if not m:
        continue
    d = json.loads(m.group(1))
    if "caras" in d:
        cel[d["foto"]] = {**d, "vector": [None] * 128}
    elif "desde" in d:
        cel[d["foto"]]["vector"][d["desde"]:d["desde"] + len(d["v"])] = d["v"]
cel = {k: v for k, v in cel.items() if None not in v["vector"]}
ref_fotos = {k: v for k, v in json.load(open(ref))["fotos"].items() if v}
fa = {k: v["descriptor"] for k, v in ref_fotos.items()}


def dist(a, b):
    return math.sqrt(sum((x - y) ** 2 for x, y in zip(a, b)))


def puntos_fa(r):
    # face-api: ojo izquierdo de la imagen, ojo derecho, boca.
    return [r["ojoIzq"]["x"], r["ojoIzq"]["y"], r["ojoDer"]["x"], r["ojoDer"]["y"], r["boca"]["x"], r["boca"]["y"]]


print("foto        ms   giro   ancho  dist celular↔face-api  puntos: desvío medio (px) / lado del recorte")
for k in sorted(cel):
    c = cel[k]
    d = dist(c["vector"], fa[k]) if k in fa else float("nan")
    extra = ""
    if c.get("puntos") and k in ref_fotos:
        p, q = c["puntos"], puntos_fa(ref_fotos[k])
        # ML Kit no dice qué ojo es «izquierdo» igual que face-api: se ordenan por x.
        ojos_p = sorted([(p[0], p[1]), (p[2], p[3])])
        ojos_q = sorted([(q[0], q[1]), (q[2], q[3])])
        pares = list(zip(ojos_p + [(p[4], p[5])], ojos_q + [(q[4], q[5])]))
        desv = sum(math.dist(a, b) for a, b in pares) / 3
        extra = f"  {desv:5.1f} / {ref_fotos[k]['caja']['w']:.0f}"
    print(f"{k:10s} {c['ms']:4d} {c['giro']:6.1f} {c['ancho']:6.3f}  {d:.3f}{extra}")

print("\npar                    celular  face-api  ¿misma?")
peor = 0.0
errores = 0
for a, b in itertools.combinations(sorted(cel), 2):
    dc = dist(cel[a]["vector"], cel[b]["vector"])
    df = dist(fa[a], fa[b]) if a in fa and b in fa else float("nan")
    misma = a.split("_")[0] == b.split("_")[0]
    ok = (dc < 0.6) == misma
    errores += not ok
    peor = max(peor, abs(dc - df))
    print(f"{a + '~' + b:22s} {dc:7.3f}  {df:8.3f}  {'sí' if misma else 'no'}{'' if ok else '  ← ERROR'}")
print(f"\ndiferencia máxima en distancias entre pares: {peor:.3f}; pares mal clasificados con 0,6: {errores}")
