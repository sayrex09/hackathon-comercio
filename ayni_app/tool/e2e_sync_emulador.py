#!/usr/bin/env python3
"""E2E en emulador: cola offline -> reinicio -> reconexión -> sin duplicados.

Usa la app real (APK debug con env/emulador.json -> Supabase LOCAL en
10.0.2.2), modo avión real y conteos directos en el Postgres local.
Al final borra el usuario anónimo creado (cascada: sus publicaciones).

  tool/e2e_sync_emulador.py [serial]

Requisitos: app instalada (flutter build apk --debug
--dart-define-from-file=env/emulador.json && adb install ...), Supabase local
en marcha (contenedor supabase_db_hackathon-comercio).
"""
import re
import subprocess
import sys
import time
# Solo parsea el volcado de uiautomator del emulador local (fuente propia,
# no entrada externa), por eso basta la stdlib.
import xml.etree.ElementTree as ET

SERIAL = sys.argv[1] if len(sys.argv) > 1 else "emulator-5554"
PKG = "pe.ayni.app"
CONT = "supabase_db_hackathon-comercio"
TITULOS = ["Pan de maiz 1", "Pan de maiz 2"]


def adb(*a, check=True):
    return subprocess.run(["adb", "-s", SERIAL, *a], capture_output=True,
                          text=True, check=check).stdout


def psql(sql):
    if re.search(r"\b(delete|update|insert|drop|alter|truncate)\b", sql, re.I) \
            and "auth.users where id =" not in sql:
        raise SystemExit("psql: solo lectura (salvo limpieza del uid de prueba)")
    return subprocess.run(["docker", "exec", CONT, "psql", "-U", "postgres",
                           "-At", "-c", sql], capture_output=True, text=True,
                          check=True).stdout.strip()


def nodos():
    adb("shell", "uiautomator", "dump", "/sdcard/ui.xml", check=False)
    xml = adb("shell", "cat", "/sdcard/ui.xml", check=False)
    if "<hierarchy" not in xml:
        return []
    out = []
    for n in ET.fromstring(xml[xml.index("<hierarchy"):]).iter("node"):
        t = "\n".join(n.get(k) or "" for k in ("text", "content-desc", "hint"))
        b = [int(x) for x in re.findall(r"\d+", n.get("bounds", ""))]
        out.append((t.strip(), b, n.get("class", "")))
    return out


def texto_pantalla():
    return "\n".join(t for t, _, _ in nodos())


def esperar(pred, desc, seg=60):
    fin = time.time() + seg
    ultimo = ""
    while time.time() < fin:
        ultimo = texto_pantalla()
        if pred(ultimo):
            print(f"  ok: {desc}")
            return ultimo
        time.sleep(1.5)
    print(ultimo)
    raise SystemExit(f"FALLO esperando: {desc}")


def tocar(sub, clase=None):
    for t, b, c in nodos():
        if sub in t and (clase is None or clase in c) and len(b) == 4:
            adb("shell", "input", "tap", str((b[0] + b[2]) // 2),
                str((b[1] + b[3]) // 2))
            return
    raise SystemExit(f"no encontrado: {sub}")


def captura(nombre):
    with open(f"build/e2e_{nombre}.png", "wb") as f:
        f.write(subprocess.run(["adb", "-s", SERIAL, "exec-out", "screencap",
                                "-p"], capture_output=True, check=True).stdout)
    print(f"  captura: build/e2e_{nombre}.png")


def lanzar():
    adb("shell", "am", "start", "-W", "-n", f"{PKG}/.MainActivity")


def reiniciar():
    adb("shell", "am", "force-stop", PKG)
    time.sleep(1)
    assert adb("shell", "pidof", PKG, check=False).strip() == "", "sigue vivo"
    print("  proceso detenido (force-stop)")
    lanzar()


def avion(on):
    adb("shell", "cmd", "connectivity", "airplane-mode",
        "enable" if on else "disable")
    print(f"  modo avión {'ON' if on else 'OFF'}")


def contar(uid):
    return psql(f"select count(*), count(distinct client_id) from publicaciones "
                f"where autor_id = '{uid}'")


def main():
    base = psql("select (select count(*) from publicaciones)||'/'||"
                "(select count(*) from auth.users)")
    print(f"base local publicaciones/usuarios = {base}")
    inicio = psql("select now()")
    avion(False)
    adb("shell", "am", "force-stop", PKG)
    adb("shell", "pm", "clear", PKG)  # estado limpio: sin sesión ni base
    print("1) arranque en línea")
    lanzar()
    esperar(lambda s: "Sesión anónima" in s and "En línea" in s,
            "sesión anónima + En línea", 90)
    uid = psql(f"select id from auth.users where created_at >= '{inicio}' "
               "order by created_at desc limit 1")
    assert re.fullmatch(r"[0-9a-f-]{36}", uid), uid
    print(f"  uid de prueba: {uid}")
    try:
        print("2) pérdida de red")
        avion(True)
        s = esperar(lambda s: "Sin conexión · modo local" in s, "modo local")
        assert "Emergencia declarada" not in s, "offline NO es emergencia"
        print("  ok: sin banner de emergencia")

        print("3) crear publicaciones sin red")
        for t in TITULOS:
            tocar("Nueva")
            esperar(lambda s: "Nueva publicación" in s, "diálogo", 15)
            tocar("Título", "EditText")
            adb("shell", "input", "text", t.replace(" ", "%s"))
            tocar("Guardar")
            esperar(lambda s, t=t: t in s, f"'{t}' en la lista", 15)
        esperar(lambda s: "2 pendientes de enviar" in s, "2 pendientes")
        assert contar(uid) == "0|0", contar(uid)
        print("  ok: servidor sin filas (0)")
        captura("1_offline_pendientes")

        print("4) reinicio de la app sin red")
        reiniciar()
        s = esperar(lambda s: all(t in s for t in TITULOS)
                    and "2 pendientes de enviar" in s,
                    "las 2 pendientes sobreviven al reinicio")
        assert s.count("servicio · pendiente") == 2, s
        captura("2_tras_reinicio_offline")

        print("5) reconexión")
        avion(False)
        esperar(lambda s: "En línea" in s and "0 pendientes de enviar" in s
                and s.count("servicio · enviada") == 2,
                "sincronizado: 0 pendientes, 2 enviadas", 120)
        c = contar(uid)
        assert c == "2|2", c
        print(f"  ok: servidor filas|client_id distintos = {c}")
        captura("3_reconectado")

        print("6) presión de duplicados: 3x 'Sincronizar ahora' + reinicio")
        for _ in range(3):
            tocar("Sincronizar ahora")
            time.sleep(0.3)
        reiniciar()
        s = esperar(lambda s: "En línea" in s
                    and "Mis publicaciones en este teléfono (2)" in s,
                    "tras reinicio en línea: 2 publicaciones locales", 90)
        time.sleep(3)
        c = contar(uid)
        assert c == "2|2", c
        assert texto_pantalla().count("servicio · enviada") == 2
        print(f"  ok: servidor sigue en {c}; local 2")
        captura("4_reinicio_en_linea")
        print("RESULTADO E2E OK")
    finally:
        avion(False)
        adb("shell", "am", "force-stop", PKG)
        print("limpieza:", psql(f"delete from auth.users where id = '{uid}' "
                                "returning id"))
        print(f"base local tras limpieza = "
              + psql("select (select count(*) from publicaciones)||'/'||"
                     "(select count(*) from auth.users)"))


if __name__ == "__main__":
    main()
