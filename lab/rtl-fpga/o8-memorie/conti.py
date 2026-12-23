"""Conti di O8 dai JSON di `misura.py`: mediane sui semi, effetto totale (core in più contro VCPL più lungo).

Velocità = f / (VCPL + f · t_x) (`fase2/NUMERI.md` §1), f = 250 MHz; rapporto fra due forme = (VCPL_a + f t) / (VCPL_b + f t).
Dati già misurati prima di questo lavoro in `noti.tsv` (seme 1), con la fonte.
Uso: python3 -I conti.py risultati/ > risultati/conti.txt     (secondo modo: conti.sh)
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
          'tetto (960 URAM)': ((0, 320, 96), (2, 480, 144), (4, 504, 151), (8, 504, 151)),
          'prudente, tetto delle LUT del core di oggi': ((0, 266, 80), (4, 331, 100)),
          'tetto, tetto delle LUT del core di oggi': ((0, 320, 96), (2, 398, 120), (4, 398, 120))}

MACCHINA = ((266, 331, 4), (266, 400, 2), (266, 420, 4), (320, 504, 4), (266, 320, 0), (266, 331, 0))   # lr10 intero: core senza O8, con O8, N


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


def lr10(cartella):
    """lr10 vero, una FPGA alla volta (`lr10.py`): costo di O8 a pari core ed effetto totale, FPGA per FPGA."""
    v, x = collections.defaultdict(dict), {}
    for p in sorted(glob.glob(os.path.join(cartella, 'lr10', 'p*.json'))):
        d = json.load(open(p))
        if 'errore' in d:
            print(f"# NON STA: lr10 {d['nome']}: {d['errore']}")
        else:
            v[(d['fpga'], d['k'], d['N'])][d['seme']] = d['vcpl']
            x[(d['fpga'], d['k'], d['N'], d['seme'])] = d
    med = {c: statistics.median(y.values()) for c, y in v.items()}
    print('## lr10 vero, una FPGA alla volta: FPGA k N semi, VCPL mediana, minimo, massimo')
    for c in sorted(v):
        print(*c, len(v[c]), f'{med[c]:g}', min(v[c].values()), max(v[c].values()))
    print('## lr10: costo di O8 a pari core, seme per seme: FPGA k N seme, VCPL senza e con O8, %')
    for p, k, N, s in sorted(x):
        if N and s in v.get((p, k, 0), {}):
            a, b = v[(p, k, 0)][s], v[(p, k, N)][s]
            print(p, k, N, s, a, b, f'{100 * (b / a - 1):+.1f}')
    print('## lr10: regola del piano: FPGA k N, differenza fra le mediane (cicli), variazione di N 0 fra i semi (cicli)')
    for p, k, N in sorted(v):
        b = list(v.get((p, k, 0), {}).values())
        if N and len(b) > 1:
            print('regola', p, k, N, f'{med[(p, k, N)] - med[(p, k, 0)]:g}', max(b) - min(b))
    print('## lr10: effetto totale di una FPGA (mediane): FPGA, core senza e con O8, N, VCPL senza e con, velocità a t_x 0, 2, 10 µs')
    for p in sorted({c[0] for c in v}):
        for k0, k1, N in ((266, 420, 4), (266, 420, 8), (320, 504, 4), (320, 504, 8), (266, 331, 4), (320, 398, 4)):
            a, b = med.get((p, k0, 0)), med.get((p, k1, N))
            if a and b:
                print(p, k0, k1, N, f'{a:g} {b:g}', ' '.join(f'{(a + F_MHZ * t) / (b + F_MHZ * t):.3f}' for t in TX))
    print('## lr10, nel programma (massimi sui semi): FPGA k N, registri pipeline, rete, core oltre 1.792/256, core con '
          'memoria, parole di memoria nel core più pieno, LLD+LST nel core che ne ha di più')
    for c in sorted(v):
        y = [x[c + (s,)] for s in v[c]]
        print(*c, *(max(d[n] for d in y) for n in ('pipeline_max', 'rete_max', 'core_oltre_v2')),
              max(d['core_con_memoria_fpga'][0] for d in y), max(d['parole_memoria_max'] for d in y), max(d['lld_lst_max'] for d in y))


def macchina(cartella):
    """lr10 senza lo stato morto, tutte le 8 FPGA: il VCPL della macchina è quello della FPGA più lenta. Senza O8, a 266 e 320 core, il seme 1 è
    già misurato (`lr10-fnxir/risultati/compila-10x10-senza-morti-k*.txt`, in noti-lr10.tsv). Tre conti: tutte le FPGA con il
    seme 1; per ogni FPGA la mediana dei semi provati; il seme migliore (altri semi solo sulle FPGA 5 e 6, le più lente).
    t_x 2,74 e 6,38 µs: la stima di `RISULTATI-LR10.md` §4."""
    v = collections.defaultdict(dict)
    d = [json.load(open(p)) for p in sorted(glob.glob(os.path.join(cartella, 'lr10sm', 'p*.json')))]
    for x in d:
        if 'errore' in x:
            print(f"# NON STA: lr10 senza stato morto {x['nome']}: {x['errore']}")
    d = [x for x in d if 'errore' not in x]
    for x in d:
        v[(x['k'], x['N'], x['fpga'])][x['seme']] = x['vcpl']
    for r in open(os.path.join(cartella, '..', 'noti-lr10.tsv')):
        if r[0] != '#':
            k, N, p, vcpl = map(int, r.split('\t')[:4])
            if v[(k, N, p)].setdefault(1, vcpl) != vcpl:
                raise SystemExit(f'lr10 senza stato morto: FPGA {p} a {k} core: {v[(k, N, p)][1]} qui, {vcpl} in lr10-fnxir')
    print('## lr10 senza stato morto: k N, VCPL di ogni FPGA (da 0 a 7), seme 1 e poi gli altri')
    for k, N in sorted({c[:2] for c in v}):
        print('macchina', k, N, ' '.join('/'.join(str(y) for _s, y in sorted(v.get((k, N, p), {}).items())) or '-' for p in range(8)))
    print('## lr10 senza stato morto: costo di O8 a pari core, seme per seme: FPGA k N seme, VCPL senza e con O8, %')
    for k, N, p in sorted(v, key=lambda c: (c[2], c[0], c[1])):
        for s in sorted(v[(k, N, p)]):
            a, b = v.get((k, 0, p), {}).get(s), v[(k, N, p)][s]
            if N and a:
                print('costo', p, k, N, s, a, b, f'{100 * (b / a - 1):+.1f}')
    for nome, scegli in (('seme1', lambda y: y.get(1)), ('mediana', lambda y: statistics.median(y.values())),
                         ('migliore', lambda y: min(y.values()))):
        print(f'## lr10 senza stato morto, {nome}: core senza e con O8, N, VCPL della macchina senza e con, velocità a t_x 0, 2.74, 6.38 µs')
        for k0, k1, N in MACCHINA:
            x = [[scegli(v[(k, n, p)]) for p in range(8) if (k, n, p) in v] for k, n in ((k0, 0), (k1, N))]
            if [len(y) for y in x] == [8, 8] and None not in x[0] + x[1]:
                a, b = map(max, x)
                print(nome, k0, k1, N, f'{a:g} {b:g}', ' '.join(f'{(a + F_MHZ * t) / (b + F_MHZ * t):.3f}' for t in (0, 2.74, 6.38)))
    print('## lr10 senza stato morto: margine sul traguardo, f (35,96 us - t_x) / VCPL: scelta core N, t_x 2.74 e 6.38 µs')
    for nome, scegli in (('seme1', lambda y: y.get(1)), ('migliore', lambda y: min(y.values()))):
        for k, N in ((266, 0), (331, 4), (420, 4)):
            x = [scegli(v.get((k, N, p), {1: None})) for p in range(8)]
            if None in x:
                continue
            b = max(x)
            print('margine', nome, k, N, ' '.join(f'{F_MHZ * (35.96 - t) / b:.2f}' for t in (2.74, 6.38)))
    print('## lr10 senza stato morto: massimi: XSEND in un core, registri pipeline, rete, core oltre 1.792/256')
    if d:
        print('massimi', *(max(x[n] for x in d) for n in ('xsend_max', 'pipeline_max', 'rete_max', 'core_oltre_v2')))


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
    print('## la stessa cosa se la FPGA più lenta fosse come la seconda: caso N k VCPL della seconda (mediana), velocità a t_x 0, 2, 10 µs')
    sec = {c: statistics.median(sorted(d['vcpl_fpga'])[-2] for d in x) for c, x in dati.items() if c[0] == 'c64'}
    for r in open(os.path.join(sys.argv[1], '..', 'noti.tsv')):
        if not r.startswith('#'):
            chip, k, N, _seme, _v, due = r.split('\t')[:6]
            x = [sorted(d['vcpl_fpga'])[-2] for d in dati.get((chip, int(k), int(N)), [])] + [int(due)]
            sec[(chip, int(k), int(N))] = statistics.median(x)
    for c in sorted(sec):
        print('seconda', *c, f'{sec[c]:g}')
    for caso, righe in CARICO.items():
        base = sec.get(('c64', righe[0][2], 0))
        for N, _core, k in righe:
            x = sec.get(('c64', k, N))
            if x and base:
                r = ' '.join(f'{(base + F_MHZ * t) / (x + F_MHZ * t):.3f}' for t in TX)
                print(f'{caso} {N} {k} {x:g} {r}')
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
    print('## tetti di core per FPGA (prudente / tetto) secondo cosa finisce prima: caso, N, URAM, BRAM, LUT come memoria, LUT in tutto, minimo')
    # libere: URAM 800 / 960 e BRAM 1.680 / 2.016 (N4 §3); LUT 1.303.680, di cui 600.960 usabili come memoria, della VU47P
    # (Vivado, P10 r. 22-24), nel caso prudente 800/960. Il core di oggi (Yosys, fase3/aws/risultati/stima-yosys.txt): 2.288
    # LUT di logica, più 180 di rete e macchina (P10 r. 27), e 3.045 LUT come memoria, di cui 320 RAM64M8 (8 LUT l'una) sono
    # il buffer degli XSEND da 4.096 voci x 32 bit; con 512 voci ne bastano 40. Programma e dati nelle URAM (oggi in BRAM).
    m512 = 3045 - 320 * 8 + 40 * 8
    for caso, bram, lutm, lutl in (('core v2 di oggi (20 BRAM: programma e dati in BRAM)', 20, 3045, 2468),
                                   ('programma e dati in URAM, buffer XSEND 4096 in LUT', 4, 3045, 2468),
                                   ('programma e dati in URAM, buffer XSEND 4096 in BRAM', 8, 3045 - 320 * 8, 2468),
                                   ('buffer XSEND 512 in LUT', 4, m512, 2468),
                                   ('buffer 512, piu cassetta v4 da mezza BRAM', 4.5, m512, 2468),
                                   ('buffer 512 e logica come Manticore (545 LUT)', 4, m512, 545),
                                   ('buffer 512, logica come Manticore, cassetta v4', 4.5, m512, 545),
                                   ('logica come Manticore, cassetta v4 e coda XSEND da 512 in BRAM', 5, m512 - 40 * 8, 545)):
        for N in (0, 2, 4, 8):
            u = 3 if N == 0 else 1 + 2 / N
            t = [[int(ur / u), int(br / bram), int(600960 * q / lutm), int(1303680 * q / (lutm + lutl))]
                 for ur, br, q in ((800, 1680, 800 / 960), (960, 2016, 1))]
            print(f'{caso} | {N} | ' + ' | '.join(f'{a} / {b}' for a, b in zip(*t)) + f' | {min(t[0])} / {min(t[1])}')
    print('## nel programma: chip k N, massimi sui semi: registri pipeline, rete, core oltre 1.792/256, core con memoria '
          'per FPGA, LLD+LST nel core che ne ha di più, SEND (mediana), parole di programma')
    for c in sorted(dati):
        x = dati[c]
        m = lambda n: max(d[n] for d in x)       # noqa: E731
        print(f"{c[0]} {c[1]} {c[2]} {m('pipeline_max')} {m('rete_max')} {m('core_oltre_v2')} "
              f"{max(max(d['core_con_memoria_fpga']) for d in x)} {m('lld_lst_max')} "
              f"{statistics.median(d['send'] for d in x):g} {m('parole_programma_max')}")
    lr10(sys.argv[1])
    macchina(sys.argv[1])


if __name__ == '__main__':
    main()
