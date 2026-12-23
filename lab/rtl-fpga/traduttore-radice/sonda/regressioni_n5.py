"""Casi a caso di N5 che oggi passano, rifatti con la strada "radice" (nessuna regressione, PIANO.md 5.2).
Gli esiti di oggi si leggono da n5-clock/fuzz/esiti, non si rifanno.
Uso: regressioni_n5.py QUANTI_PER_FAMIGLIA [LAVORI] [SALTA]"""
import collections
import json
import lzma
import multiprocessing
import os
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
N5 = os.path.join(QUI, "..", "..", "n5-clock")
sys.path[:0] = [QUI, os.path.join(N5, "fuzz"), os.path.join(N5, "fnxir2"), os.path.join(N5, "..", "fase1", "fnxir")]
FAM = {"mem": ("pm_fix_mem", 1), "vicine": ("pm_fix_vic", 1), "bersaglio": ("pm_fix_ber", 1), "firmem": ("pm_fix_fm", 1),
       "bersaglio2": ("pm_fix4_b2", 1), "fuzz_n5": ("seme1_giro13", 1)}


def uno(a):
    fam, k, seme = a
    import fuzz_n5
    import prova_mirata as M
    import prova2 as P
    import innesto
    innesto.metti(P, sys.modules["converti"])
    if fam == "fuzz_n5":
        out, testo = fuzz_n5.un_caso((k, seme, 200))
    else:
        M._STATO["famiglia"] = fam
        fuzz_n5.genera = M._genera
        out, testo = fuzz_n5.un_caso((k, seme, 200))
    return fam, k, out, testo


if __name__ == "__main__":
    n, lav = int(sys.argv[1]), int(sys.argv[2]) if len(sys.argv) > 2 else 4
    salta = int(sys.argv[3]) if len(sys.argv) > 3 else 0
    casi = []
    for fam, (f, seme) in FAM.items():
        r = [json.loads(x) for x in lzma.open(os.path.join(N5, "fuzz", "esiti", f + ".jsonl.xz"), "rt")]
        casi += [(fam, x["caso"], seme) for x in sorted(r, key=lambda x: x["caso"]) if x["esito"] == "accettato_uguale"][salta:salta + n]
    conto = collections.Counter()
    with multiprocessing.Pool(lav, maxtasksperchild=1) as pool:
        for fam, k, out, testo in pool.imap_unordered(uno, casi):
            conto[(fam, out["esito"])] += 1
            if out["esito"] != "accettato_uguale":
                print("CASO", fam, k, out["esito"], out.get("msg", "")[:250], flush=True)
    print("CONTO regressioni N5", {f"{a} {b}": c for (a, b), c in sorted(conto.items())})
