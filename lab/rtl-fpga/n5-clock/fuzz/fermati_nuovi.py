"""Casi accettati e uguali a Verilator con il convertitore A (per esempio di prima di una correzione) e fermati con il
convertitore B (di oggi): sono fermate sbagliate o buchi che il banco con il seme 1 non ha visto? Per ogni caso si
rifà il confronto con il convertitore A (FNX_CONVERTI) e con i semi del banco 2..N+1, modi v2 e v0; ci si
ferma alla prima differenza del caso (basta una per dire che il convertitore A sbaglia).
Uso: FNX_CONVERTI=.../converti.py python3 -I fermati_nuovi.py SEME A/esiti.jsonl B/esiti.jsonl [N_SEMI] [PAR]
"""
import json
import multiprocessing
import os
import random
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fuzz_n5 as F  # noqa: E402


def un_caso(arg):
    k, seme, n_semi = arg
    F._converti_alternativo()
    import prova2 as P
    import banco2 as B2
    r = random.Random(seme * 1000003 + k)
    testo, usati = F.genera(r)
    cal_scelto = r.choice(F.CALENDARI)
    clock = [c for c in cal_scelto if c.split("=")[0] in usati]
    d = tempfile.mkdtemp(prefix="n5fn_")
    try:
        v = os.path.join(d, "q.v")
        with open(v, "w") as f:
            f.write(testo)
        p = P.prepara([v], "q", clock, d)
        diversi = []
        for sb in range(2, 2 + n_semi):
            for modo in ("v2", "v0"):
                try:
                    P.corsa(p, modo, sb, 200, ["rst", "rst_n"])
                except B2.Differenza as e:
                    diversi.append(f"seme banco {sb} {modo}: {str(e)[:120]}")
                    return k, diversi
        return k, diversi
    finally:
        shutil.rmtree(d, ignore_errors=True)


def main(argv):
    seme, fa, fb = int(argv[0]), argv[1], argv[2]
    n_semi = int(argv[3]) if len(argv) > 3 else 16
    par = int(argv[4]) if len(argv) > 4 else 2
    a = {json.loads(x)["caso"]: json.loads(x) for x in open(fa) if x.strip()}
    b = {json.loads(x)["caso"]: json.loads(x) for x in open(fb) if x.strip()}
    casi = sorted(k for k in a if a[k]["esito"] == "accettato_uguale" and b.get(k, {}).get("esito") == "fermato")
    print(f"casi accettati e uguali in A e fermati in B: {len(casi)}: {casi}")
    with multiprocessing.Pool(par, maxtasksperchild=1) as pool:
        res = sorted(pool.imap_unordered(un_caso, [(k, seme, n_semi) for k in casi]))
    mai = [k for k, dv in res if not dv]
    for k, dv in res:
        print(f"caso {k}: " + (f"DIVERSO con A: {dv[0]}" if dv else
                               f"uguale con A in tutte le {2 * n_semi} corse") + f" | B: {b[k]['msg'][90:200]}")
    print(f"con A diversi da Verilator con almeno un seme del banco 2..{1 + n_semi}: {len(casi) - len(mai)} su "
          f"{len(casi)}; mai diversi: {len(mai)}: {mai}")


if __name__ == "__main__":
    main(sys.argv[1:])
