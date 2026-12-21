"""Rapporti citati in RISULTATI-KO-FINE.md, rifatti da conto.json e risveglio-base.json (regola: ogni conto da un
programma salvato). Uso: python3 -I ko_fine_rapporti.py risultati/ko-fine/conto.json risultati/risveglio-base.json"""
import json
import sys

c = json.load(open(sys.argv[1]))['C_266']
S = json.load(open(sys.argv[2]))['C_266']['S_contro_intero']
g = {n: x['guadagno'] for n, x in c.items()}
print('F-provato F2 / S\' F1 (base di oggi)      ', round(g['F_provato_F2'] / g['Sp'], 4))
print('F-provato F2 / S\'-F2 (stessa pulizia)    ', round(g['F_provato_F2'] / g['Sp_F2'], 4))
print('F-provato F1 / S\' (stessa pulizia)       ', round(g['F_provato_F1'] / g['Sp'], 4))
print('parte della sola pulizia F2 nel salto     ', round((g['Sp_F2'] - g['Sp']) / (g['F_provato_F2'] - g['Sp']), 3))
print('F-provato F1 contro F2 (differenza)       ', round(g['F_provato_F2'] / g['F_provato_F1'] - 1, 4))
print('F-tutto F1: recupero del guadagno perso   ', round((g['F_tutto_F1'] - g['Sp']) / (S - g['Sp']), 3), 'S =', round(S, 4))
print('F-provato F2: distanza da 1,15            ', round(1.15 / g['F_provato_F2'] - 1, 4))

# confronto a pari k fra F-provato e S' (stessa pulizia), dalle compilazioni salvate
import os  # noqa: E402
D = os.path.join(os.path.dirname(sys.argv[1]), 'compilati')
for a, b in (('F_provato_F2', 'Sp_F2'), ('F_provato_F1', 'Sp')):
    x, y = json.load(open(os.path.join(D, a + '.json'))), json.load(open(os.path.join(D, b + '.json')))
    pari = [(M, k) for M in ('M1', 'M2') for k in x[M] if k in y[M] and x[M][k]['sta'] and y[M][k]['sta']]
    meglio = sum(x[M][k]['vcpl'] < y[M][k]['vcpl'] for M, k in pari)
    print(f'{a} contro {b}: VCPL più basso in {meglio} k su {len(pari)}')
# bit per l'host di B1 contro S', e diluizione del K più alto (chip intero fino a K, 1,15 dopo)
v = json.load(open(os.path.join(os.path.dirname(sys.argv[1]), 'varianti-riassunto.json')))['varianti']
bit = {n: x['conti'].get('ingressi_host_bit_per_ciclo') for n, x in v.items()}
print('bit B1 / S\'', round(min(bit[n] for n in bit if n.startswith('B1')) / bit['Sp'], 2), '-',
      round(max(bit[n] for n in bit if n.startswith('B1')) / bit['Sp'], 2))
N = json.load(open(os.path.join(os.path.dirname(sys.argv[1]), 'ko-k.json')))['N']
N.update({'C6': 147884, 'C7': 205209, 'C8': 76072})          # da risultati/risveglio.json
for c in ('A', 'C6', 'C7', 'C8'):
    print(f'K = 8.000, carico {c} ({N[c]} cicli): {N[c] / (8000 + (N[c] - 8000) / 1.15):.3f}')
