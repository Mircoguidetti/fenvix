"""Conti di O8 dai JSON di `misura.py`: mediane sui semi, effetto totale (core in più contro VCPL più lungo).

Velocità = f / (VCPL + f · t_x) (`fase2/NUMERI.md` §1), f = 250 MHz; rapporto fra due forme = (VCPL_a + f t) / (VCPL_b + f t).
Dati già misurati prima di questo lavoro in `noti.tsv` (seme 1), con la fonte.
Uso: python3 -I conti.py risultati/ > risultati/conti.txt     (secondo modo: conti.awk)
"""
import collections
import glob
import json
import os
import statistics
import sys

F_MHZ = 250
TX = (0, 2, 10)                                  # µs
# (core per FPGA, k della corsa) per il carico di lr10: senza O8, 1 su 2, 1 su 4 e 1 su 8 (4 BRAM per core, N4 §3)
CARICO = {'prudente (800 URAM)': ((0, 266, 80), (2, 400, 120), (4, 420, 126), (8, 420, 126)),
          'tetto (960 URAM)': ((0, 320, 96), (2, 480, 144), (4, 504, 151), (8, 504, 151))}


def leggi(cartella):
    v, dati = collections.defaultdict(dict), collections.defaultdict(list)
    for chip in ('gem', 'c64'):
        for p in sorted(glob.glob(os.path.join(cartella, chip, 'k*.json'))):
            d = json.load(open(p))
            if d['N'] == 'oggi':
                continue
            v[(chip, d['k'], d['N'])][d['seme']] = d.get('vcpl')
            if 'errore' in d:
                print(f"# NON STA: {chip} {d['nome']}: {d['errore']}")
            else:
                dati[(chip, d['k'], d['N'])].append(d)
    for r in open(os.path.join(cartella, '..', 'noti.tsv')):
        if not r.startswith('#'):
            chip, k, N, seme, vcpl = r.split('\t')[:5]
            v[(chip, int(k), int(N))].setdefault(int(seme), int(vcpl))
    return v, dati


def main():
    v, dati = leggi(sys.argv[1])
    med = {}
    print('## VCPL per forma: chip k N semi mediana minimo massimo')
    for c in sorted(v):
        x = [y for y in v[c].values() if y]
        if len(x) == len(v[c]):                  # una forma che non sta con qualche seme non ha una mediana
            med[c] = statistics.median(x)
            print(f'{c[0]} {c[1]} {c[2]} {len(x)} {med[c]:g} {min(x)} {max(x)}')
        else:
            print(f'{c[0]} {c[1]} {c[2]} {len(x)}/{len(v[c])} stanno: {x}')
    print('## costo di O8 a pari core: chip k N (mediana su mediana di N 0, %), variazione di N 0 fra i semi (%)')
    for c in sorted(med):
        b = (c[0], c[1], 0)
        if c[2] and b in med:
            x = list(v[b].values())
            print(f'{c[0]} {c[1]} {c[2]} {100 * (med[c] / med[b] - 1):+.1f} {100 * (max(x) - min(x)) / med[b]:.1f}')
    print('## costo di O8 seme per seme (stessa divisione di KaHyPar di partenza): chip k N semi, mediana minimo massimo (%)')
    for c in sorted(med):
        b = (c[0], c[1], 0)
        r = sorted(100 * (x / v[b][s] - 1) for s, x in v[c].items() if c[2] and v.get(b, {}).get(s))
        if r:
            print(f'{c[0]} {c[1]} {c[2]} {len(r)} {statistics.median(r):+.1f} {r[0]:+.1f} {r[-1]:+.1f}')
    print('## effetto totale al carico di lr10 (64 core): caso N core k VCPL core_in_piu(%) velocità a t_x 0, 2, 10 µs')
    for caso, righe in CARICO.items():
        base = med.get(('c64', righe[0][2], 0))
        for N, core, k in righe:
            x = med.get(('c64', k, N))
            if x and base:
                r = ' '.join(f'{(base + F_MHZ * t) / (x + F_MHZ * t):.3f}' for t in TX)
                print(f'{caso} {N} {core} {k} {x:g} {100 * (core / righe[0][1] - 1):.0f} {r}')
    print('## FPGA piena: chip, k migliore (mediana) senza O8 entro 266 core e con O8 entro 420, velocità con t_x 0')
    for chip in ('gem', 'c64'):
        s = [(med[c], c[1], c[2]) for c in med if c[0] == chip and c[2] == 0 and c[1] <= 266]
        o = [(med[c], c[1], c[2]) for c in med if c[0] == chip and (c[2] in (4, 8) and c[1] <= 420 or c[2] == 2 and c[1] <= 400)]
        if s and o:
            print(f'{chip} senza O8 k {min(s)[1]} VCPL {min(s)[0]:g}; con O8 k {min(o)[1]} N {min(o)[2]} VCPL {min(o)[0]:g}; '
                  f'{min(s)[0] / min(o)[0]:.3f}')
    print('## copie di Gemmini in una FPGA (k 80): core_per_FPGA copie; URAM di dati servite dalla forma')
    for core in (266, 320, 400, 480, 420, 504):
        print(core, core // 80)
    print('## nel programma: chip k N, massimi sui semi: registri pipeline, rete, core oltre 1.792/256, core con memoria '
          'per FPGA, LLD+LST nel core che ne ha di più, SEND (mediana), parole di programma')
    for c in sorted(dati):
        x = dati[c]
        m = lambda n: max(d[n] for d in x)       # noqa: E731
        print(f"{c[0]} {c[1]} {c[2]} {m('pipeline_max')} {m('rete_max')} {m('core_oltre_v2')} "
              f"{max(max(d['core_con_memoria_fpga']) for d in x)} {m('lld_lst_max')} "
              f"{statistics.median(d['send'] for d in x):g} {m('parole_programma_max')}")


if __name__ == '__main__':
    main()
