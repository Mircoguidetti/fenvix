"""Rapporti con Verilator dai file di misura_avx2.sh (righe "corsa N | nome interno esterno | ...").

Per ogni chip (file): rapporto di ogni programma con Verilator NELLA STESSA CORSA: le strade senza AVX-512 (gen_b4,
avx2_b4, avx2_b8) contro vl_noavx, quelle con AVX-512 (tile_b8, strette_b8) contro vl_native. Primo modo: mediana
delle corse (numero del banco). Secondo modo, indipendente: media geometrica delle corse sul tempo del processo intero
preso da fuori. Rapporto avx2 / gen_b4 nella stessa corsa.
Stima prudente a 16 tile (solo lì: il fattore 1,13 è dei lotti di oggi a 16 tile, RIPORTATO da
RISULTATO-tile-condiviso.md): prudente = (avx2 / vl_noavx) × 1,13 / (tile_b8 / vl_native), tutto misurato oggi.
Uso: python3 -I calcola.py FILE... (risultati/misura-NgM-S.txt: i file dello stesso chip si mettono insieme)
"""
import math
import re
import statistics
import sys

SENZA = ('gen_b4', 'avx2_b4', 'avx2_b8')
CON = ('tile_b8', 'strette_b8')
F113 = 1.13


def leggi(p):
    corse = []
    for riga in open(p):
        if riga.startswith('corsa'):
            d = {}
            for parte in riga.split('|')[1:]:
                n, a, b = parte.split()
                d[n] = (float(a), float(b))
            corse.append(d)
    return corse


def geo(v):
    return math.exp(sum(math.log(x) for x in v) / len(v))


def rapporti(corse, k):
    """k = 0: interno, 1: esterno. Per programma, lista dei rapporti corsa per corsa."""
    r = {}
    for d in corse:
        for n in SENZA:
            if n in d:
                r.setdefault(n, []).append(d[n][k] / d['vl_noavx'][k])
        for n in CON:
            r.setdefault(n, []).append(d[n][k] / d['vl_native'][k])
        for n in ('avx2_b4', 'avx2_b8'):
            if n in d:
                r.setdefault(f'{n}/gen_b4', []).append(d[n][k] / d['gen_b4'][k])
        r.setdefault('vl_native/vl_noavx', []).append(d['vl_native'][k] / d['vl_noavx'][k])
    return r


gruppi = {}
for p in sys.argv[1:]:
    gruppi.setdefault(re.search(r'misura-(\d+)g16-', p).group(1), []).append(p)
for chip in sorted(gruppi, key=int):
    p = ' '.join(sorted(gruppi[chip]))
    corse = [d for q in sorted(gruppi[chip]) for d in leggi(q)]
    ri, re_ = rapporti(corse, 0), rapporti(corse, 1)
    print(f'## {chip} tile: {len(corse)} corse ({p})')
    print(f'Verilator cicli/s, mediana: senza AVX-512 {statistics.median(d["vl_noavx"][0] for d in corse):.0f}, '
          f'native {statistics.median(d["vl_native"][0] for d in corse):.0f}')
    for n in SENZA + CON + ('avx2_b4/gen_b4', 'avx2_b8/gen_b4', 'vl_native/vl_noavx'):
        if n not in ri:
            continue
        v = ri[n]
        print(f'{n}: interno da {min(v):.2f} a {max(v):.2f}, mediana {statistics.median(v):.2f}; '
              f'esterno media geometrica {geo(re_[n]):.2f}')
    if chip == '16':
        for n in ('avx2_b4', 'avx2_b8', 'gen_b4'):
            if n not in ri:
                continue
            a = statistics.median(ri[n]) * F113 / statistics.median(ri['tile_b8'])
            b = geo(re_[n]) * F113 / geo(re_['tile_b8'])
            print(f'STIMA PRUDENTE {n} (macchina come RISULTATO-tile-condiviso.md): {a:.2f} (mediane, banco); '
                  f'{b:.2f} (medie geometriche, tempo da fuori)')
