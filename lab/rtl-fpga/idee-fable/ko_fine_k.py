"""Strada "K più alto di K_S" del knock-out fine (RISULTATI-KO-FINE.md, revisore esterno dei risultati giro 2).

Quante costanti nascono in F-provato e F-tutto se un valore conta come fermo da K invece che da K_S = 89, sugli 8
carichi corti A, B, C0-C5 (con 8 carichi il numero è un tetto: C6 e C7 possono solo togliere costanti). Usa le
funzioni di ko_fine.py così come sono.
Uso: /home/claude/strumenti/venv/bin/python -I ko_fine_k.py DATI USCITA.json
"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ko_fine as KF  # noqa: E402
import knockout as KO  # noqa: E402

KS = (89, 2600, 4000, 8000)
CORTI = ('A', 'B', 'C0', 'C1', 'C2', 'C3', 'C4', 'C5')


def uno(arg):
    dati, c, K = arg
    b = KF.base(dati)
    fc = KO.fnx.leggi_testo(KF.testo_carico(dati, b, c))
    nodi, regs = KF.candidati(fc, b['m'], b['S1'])
    return c, K, KF.traccia(fc, nodi, regs, b['N'][c], K)


def main():
    dati, usc = sys.argv[1:3]
    b = KF.base(dati)
    f, m = b['f'], b['m']
    W_uno = {p for p in b['W'] if b['quanti_carichi'][p] == 1}
    W_prov = b['W'] - W_uno
    nodi, regs = KF.candidati(f, m, b['S1'])
    tutti = nodi + regs
    regioni = {'F_provato': [v for v in tutti if KF.in_insieme(KO.nasce(f, m, v), W_prov)],
               'F_tutto': [v for v in tutti if KF.in_insieme(KO.nasce(f, m, v), b['W'])]}
    tr = {}
    with ProcessPoolExecutor(4) as ex:
        for c, K, t in ex.map(uno, [(dati, c, K) for K in KS for c in CORTI]):
            tr[(c, K)] = t
            print(c, K, 'fatto', flush=True)
    out = {'carichi': CORTI, 'N': {c: b['N'][c] for c in CORTI}}
    for K in KS:
        trK = {c: tr[(c, K)] for c in CORTI}
        out[str(K)] = {n: len(KF.costanti_da(trK, CORTI, a)) for n, a in regioni.items()}
        print('K', K, out[str(K)], flush=True)
    json.dump(out, open(usc, 'w'), indent=1, sort_keys=True)


if __name__ == '__main__':
    main()
