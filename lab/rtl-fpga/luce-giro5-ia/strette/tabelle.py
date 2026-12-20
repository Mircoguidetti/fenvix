"""Parole strette: tabella riassuntiva di tutte le serie di misura.sh (risultati/misura-*-[abc].txt) e di
misura_esterna.sh (risultati/esterna-*-strette.txt): per chip e per lotti, numero di corse, intervallo e mediana del
rapporto con Verilator su tutte le corse insieme, e mediana di ogni serie. In più il rapporto strette / tile nella
stessa corsa (non dipende da Verilator).
Uso: python3 -I tabelle.py [CARTELLA_RISULTATI]   (stampa la tabella; si salva in risultati/tabelle.txt)"""
import glob
import os
import re
import statistics
import sys

R = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'risultati')
rx = re.compile(r'verilator (\d+) \| 8 corsie: tile (\d+) \(([\d.]+)\) strette (\d+) \(([\d.]+)\) \| '
                r'16 corsie: tile (\d+) \(([\d.]+)\) strette (\d+) \(([\d.]+)\)')


def riga(nome, v):
    return f'| {nome} | {len(v)} | {min(v):.2f}-{max(v):.2f} | {statistics.median(v):.2f} |'


print('| Chip e lotti | Corse | Da-a | Mediana |')
print('| --- | --- | --- | --- |')
for chip in ('4g16', '8g16', '16g16'):
    tutte = {}
    per_serie = {}
    for f in sorted(glob.glob(os.path.join(R, f'misura-{chip}-[abc].txt'))):
        serie = os.path.basename(f)[-5]
        for x in open(f):
            m = rx.search(x)
            if not m:
                continue
            v = float(m.group(1))
            t8, s8, t16, s16 = (float(m.group(k)) for k in (2, 4, 6, 8))
            for nome, val in (('verilator cicli/s', v), ('tile 8 corsie', t8 / v), ('strette 8 corsie', s8 / v),
                              ('tile 16 corsie', t16 / v), ('strette 16 corsie', s16 / v),
                              ('strette / tile, 8 corsie', s8 / t8), ('strette / tile, 16 corsie', s16 / t16)):
                tutte.setdefault(nome, []).append(val)
                per_serie.setdefault(nome, {}).setdefault(serie, []).append(val)
    for nome, v in tutte.items():
        med = ', '.join(f'{s} {statistics.median(x):.2f}' for s, x in sorted(per_serie[nome].items()))
        print(riga(f'{chip} {nome}', v)[:-2] + f' (serie {med}) |' if nome != 'verilator cicli/s'
              else f'| {chip} {nome} | {len(v)} | {min(v):.0f}-{max(v):.0f} | {statistics.median(v):.0f} |')
    est = []
    for x in open(os.path.join(R, f'esterna-{chip}-strette.txt')):
        m = re.search(r'rapporto_b8 ([\d.]+)', x)
        if m:
            est.append(float(m.group(1)))
    print(riga(f'{chip} strette 16 corsie, secondo modo (tempo da fuori)', est))
