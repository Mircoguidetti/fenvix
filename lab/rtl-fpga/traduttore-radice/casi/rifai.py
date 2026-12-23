"""Rifa' i casi di attesi.tsv e stampa solo quelli con un esito diverso da quello atteso.
Uso: rifai.py oggi|radice [GRUPPO|tutti] [PARTE/PARTI] [LAVORI] [scrivi]     (scrivi: mette in attesi.tsv gli esiti trovati)"""
import collections
import os
import re
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(QUI, "..", "raccolte"))
import lancia  # noqa: E402

PROVA = os.path.join(QUI, "..", "sonda", "prova.py")
TAB = os.path.join(QUI, "attesi.tsv")


def esito(modo, r):
    file_v = ",".join(os.path.join(QUI, f) for f in r[1].split(","))
    with tempfile.TemporaryDirectory(prefix="rifai_") as d:
        env = dict(os.environ, TMPDIR=d, OBJCACHE=os.path.join(QUI, "..", "raccolte", "cc.sh"))
        try:
            p = lancia.run(["python3", "-I", PROVA, modo, file_v, r[2], r[3], r[4], r[5]], timeout=100, env=env)
        except subprocess.TimeoutExpired:
            return "lento", ""
    o = (p.stdout.strip().split("\n") or [""])[-1]
    for segno, nome in (("RIFERIMENTO INSTABILE", "instabile"), ("RIFERIMENTO INDEFINITO", "indefinito"), ("SENZA RIFERIMENTO", "senza riferimento"), ("DIFFERENZA", "DIVERSO"), ("| 0 differenze", "passa"), ("FERMATO", "fermato")):
        if segno in o:
            return nome, o.split(".v ", 1)[-1][:220]
    return "guasto", (p.stderr.strip().split("\n") or [""])[-1][:220]


def main(a):
    modo, gruppo = a[0], a[1] if len(a) > 1 else "tutti"
    parte, parti = map(int, (a[2] if len(a) > 2 else "0/1").split("/"))
    tutte = [x.rstrip("\n").split("\t") for x in open(TAB) if not x.startswith("#")]
    righe = [r for r in tutte if gruppo in ("tutti", r[0])]
    righe = [r for i, r in enumerate(righe) if i % parti == parte]
    t0, conto, contro = time.time(), collections.Counter(), 0
    with ThreadPoolExecutor(int(a[3]) if len(a) > 3 else os.cpu_count()) as ex:
        for r, (e, dett) in zip(righe, ex.map(lambda r: esito(modo, r), righe)):
            conto[e] += 1
            if len(a) > 4:
                r[6] = e
            if modo == "radice" and r[6] != e or len(a) > 4 and e != "passa":
                contro += r[6] != e
                print("CASO", r[1], "|", e, "ATTESO", r[6], "|", re.sub(r"/\S*/", "", dett), flush=True)
    if len(a) > 4:
        with open(TAB) as f:
            testa = [x for x in f if x.startswith("#")]
        with open(TAB, "w") as f:
            f.writelines(testa + ["\t".join(r) + "\n" for r in tutte])
    print("CONTO casi", modo, gruppo, dict(conto), "| diversi dall'atteso:", contro, f"| {time.time() - t0:.0f} s, {len(righe)} casi")
    return 1 if contro else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
