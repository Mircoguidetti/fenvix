"""Passa un elenco (file TAB top TAB esito atteso) dal traduttore e stampa una riga per caso.
Uso: elenco.py ELENCO.tsv CARTELLA_RACCOLTE oggi|radice [PARTE/PARTI] [LAVORI]"""
import collections
import os
import re
import sys
import time
from concurrent.futures import ThreadPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, QUI)
import pilota as K  # noqa: E402


def corto(e):
    return re.sub(r":.*", "", e, flags=re.S).strip()


def main(a):
    K.MODO = a[2]
    parte, parti = map(int, (a[3] if len(a) > 3 else "0/1").split("/"))
    righe = [r.rstrip("\n").split("\t") for r in open(a[0]) if r.strip() and not r.startswith("#")]
    righe = [r for i, r in enumerate(righe) if i % parti == parte]
    os.makedirs(K.LAV + "/t", exist_ok=True)
    t0 = time.time()

    def uno(r):
        t = time.time()
        e = K.caso((r[0].split("/")[0], os.path.join(a[1], r[0]), r[1]))[3]
        return r, e, time.time() - t
    conto, contro = collections.Counter(), 0
    with ThreadPoolExecutor(int(a[4]) if len(a) > 4 else os.cpu_count()) as ex:
        for r, e, t in ex.map(uno, righe):
            c = corto(e)
            conto[c] += 1
            nota = ""
            if len(r) > 2 and r[2] and r[2] != c:
                contro += 1
                nota = "  ATTESO " + r[2]
            dett = ":" + e.split(":", 1)[1].split("\n")[0][:160] if ":" in e and "saltato" not in e else ""
            print("CASO", r[0], r[1], "|", c + dett + nota, f"| {t:.1f}s", flush=True)
    print("CONTO", a[2], dict(conto), "| diversi dall'atteso:", contro, f"| {time.time() - t0:.0f} s, {len(righe)} casi")
    return 1 if contro else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
