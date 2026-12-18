"""Luce giro 4, E1: velocità di UN test contro la latenza L del core (compilatore vero, usato da fuori).

Per ogni k e ogni L compila il chip con `compila_fpga.compila_fpga` (F FPGA, catene sì, spostamento no, come in
`fase2/analisi/limite_calendario.py`) e, per ogni FPGA, calcola i limiti `cammino`, `carico`, `core` di quel file
(stesse funzioni, importate). Scrive una riga JSON per ogni (k, L): VCPL, limiti della FPGA con il VCPL più alto.
Nessun file della fase 2 cambia.

Uso: /home/claude/strumenti/venv/bin/python sweep_L.py CHIP.fnx F USCITA.json --k 32 64 128 256 --L 14 10 7 4 2 1
"""
import argparse
import hashlib
import json
import os
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
F2 = os.path.join(QUI, '..', '..', 'fase2')
sys.path[:0] = [os.path.join(F2, 'compilatore'), os.path.join(F2, 'motore'), os.path.join(F2, 'analisi'),
                os.path.join(F2, '..', 'fase1', 'fnxir')]
import calendario  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
import limite_calendario as LC  # noqa: E402


def una(f, F, k, L):
    righe = []
    originale = calendario._registri

    def avvolta(P, W):
        r = originale(P, W)
        cammino, carico, core, _q = LC.limiti(P.nodi, L)
        righe.append(dict(vcpl=P.vcpl, cammino=cammino, carico=carico, core=core, nodi=len(P.nodi)))
        return r
    calendario._registri = avvolta
    try:
        t0 = time.time()
        _d, _p, info = compila_fpga.compila_fpga(f, F, k=k, L=L, catene=True, sposta=False)
    finally:
        calendario._registri = originale
    peggiore = max(righe, key=lambda r: r['vcpl'])
    return dict(k=k, L=L, F=F, vcpl=info['vcpl'], secondi=round(time.time() - t0, 1), **{
        'fpga_' + c: peggiore[c] for c in ('cammino', 'carico', 'core', 'nodi')})


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int)
    a.add_argument('uscita')
    a.add_argument('--k', type=int, nargs='+', default=[32, 64, 128, 256])
    a.add_argument('--L', type=int, nargs='+', default=[14, 10, 7, 4, 2, 1])
    x = a.parse_args()
    testo = open(x.fnx).read()
    sha = hashlib.sha256(testo.encode()).hexdigest()[:16]
    f = fnx.leggi_testo(testo)
    out = []
    for k in x.k:
        for L in x.L:
            r = una(f, x.F, k, L)
            r['sha'] = sha
            print(json.dumps(r), flush=True)
            out.append(r)
    json.dump(out, open(x.uscita, 'w'), indent=1)


if __name__ == '__main__':
    main()
