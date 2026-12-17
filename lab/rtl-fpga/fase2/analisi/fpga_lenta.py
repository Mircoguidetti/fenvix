"""T6 (FRA-FPGA.md §8, NUMERI.md §2): perché nel Rocket a 64 core a F = 8 una FPGA ha VCPL 4.193 e le altre
2.613-2.683? Compila come misura_fra_fpga.py e, per ogni FPGA, stampa: VCPL, cammino critico del suo programma
legalizzato (in istruzioni, come analisi/misura_cammino.py), istruzioni per core (massimo e media), NOP, registri
usati al massimo, memorie e loro bit. Il compilatore non si tocca: si avvolge compila.compila per vedere ogni W.
Uso: venv/python analisi/fpga_lenta.py file.fnx [F] [--k K]
"""
import argparse
import hashlib
import os
import statistics
import sys
import time

QUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [os.path.join(QUI, '..', 'compilatore'), os.path.join(QUI, '..', '..', 'fase1', 'fnxir')]
import compila  # noqa: E402
import compila_fpga  # noqa: E402
import fnx  # noqa: E402
from legalizza import CAMPI_REG  # noqa: E402


def cammino(W):
    """Istruzioni sul cammino più lungo del programma legalizzato (SET esclusi), come misura_cammino.py."""
    I = W.istr
    prod = {d['rd']: k for k, d in enumerate(I) if d['rd'] is not None}
    prof = {}
    for k, d in enumerate(I):
        if d['nome'] == 'SET':
            continue
        best = 0
        for c in CAMPI_REG:
            if c in d and d[c] in prod and prod[d[c]] in prof:
                best = max(best, prof[prod[d[c]]])
        prof[k] = best + 1
    return max(prof.values()) if prof else 0


def main():
    a = argparse.ArgumentParser()
    a.add_argument('fnx')
    a.add_argument('F', type=int, nargs='?', default=8)
    a.add_argument('--k', type=int, default=256)
    x = a.parse_args()
    testo = open(x.fnx).read()
    print(f'# {x.fnx} (sha {hashlib.sha256(testo.encode()).hexdigest()[:16]}), F {x.F}, k {x.k} per FPGA')
    f = fnx.leggi_testo(testo)
    visti = []
    originale = compila.compila

    def avvolta(W, *args, **kw):
        r = originale(W, *args, **kw)
        visti.append((W, r))
        return r
    compila.compila = avvolta
    t0 = time.time()
    _doc, _prog, info = compila_fpga.compila_fpga(f, x.F, k=x.k)
    compila.compila = originale
    print(f'VCPL {info["vcpl"]}, per FPGA {info["vcpl_fpga"]}; {time.time() - t0:.0f} s')
    for p, (W, (_d, _pr, i)) in enumerate(visti[-x.F:]):
        istr = list(i['istruzioni'].values())
        mem = [(m['nome'], m['P'] * m['w']) for m in W.memorie.values()]
        nop = i.get('nop') or {}
        print(f'FPGA {p}: VCPL {i["vcpl"]}, cammino critico {cammino(W)} istruzioni, istruzioni del programma '
              f'{len(W.istr)}, per core max {max(istr)} media {statistics.mean(istr):.0f} ({len(istr)} core), NOP max '
              f'{max(nop.values()) if nop else 0}, registri max {max(i["registri"].values()) if i["registri"] else 0}, invii {i["invii"]}, '
              f'copie {i["copie"]}, memorie {len(mem)}, bit {sum(z[1] for z in mem)}, le più grandi {sorted(mem, key=lambda z: -z[1])[:3]}')


if __name__ == '__main__':
    main()
