#!/usr/bin/env python3
"""Conti piccoli citati in MERCATO.md, fatti da programma (secondo modo: calcoli/piccoli.awk).
Uso: python3 -I calcoli/piccoli.py > calcoli/uscita_piccoli.txt
1) Incasso all'anno se prendessimo tutte le aziende dei gruppi A e B (contate da dati/gruppi-per-azienda.csv):
   per cliente 44.620 $ con 1 macchina e 133.860 $ con 3 (STIMATO, studi/prezzi/PREZZI.md §4.2, prezzo medio);
   e con il numero raddoppiato (ipotesi per il gruppo D, STIMATO).
2) Compilazione: nostro flusso 2.202-2.711 s contro circa 377 s di Verilator (RIPORTATO da ../aziende-ai/ANALISI.md).
3) Peso di D1 (nessuna fonte) fuori dalla Cina, e peso di D fuori dalla Cina senza Cadence e Synopsys.
4) S minimo per il prezzo medio 23 $/h con w = 0,25 (formula di PREZZI.md): S = (F2 + 23 + w×ing)/(CPU + w×ing).
5) Contratto mediano Synopsys (Vendr, 28.000 $/anno, RIPORTATO in PREZZI.md §2.2) diviso su 8.760 e 2.000 ore."""
import csv, os
D = os.path.dirname(os.path.abspath(__file__)) + '/../dati/'
righe = list(csv.DictReader(open(D + 'gruppi-per-azienda.csv'), delimiter=';'))
ab = sum(1 for r in righe if r['gruppo'] in ('A', 'B'))
a_fuori = sum(1 for r in righe if r['gruppo'] == 'A' and r['zona'] == 'fuori')
print(f'aziende A+B: {ab}; A fuori dalla Cina: {a_fuori}')
for nome, per in [('1 macchina', 44620), ('3 macchine', 133860)]:
    print(f'incasso {nome}: {ab} x {per} = {ab * per} $; raddoppiato: {2 * ab * per} $')
for t in (2202, 2711):
    print(f'compilazione {t} s / 377 s = {t / 377:.2f}')
fuori = [r for r in righe if r['zona'] == 'fuori']
d1 = sum(1 for r in fuori if r['gruppo'] == 'D1')
print(f'D1 fuori dalla Cina: {d1} su {len(fuori)} = {100 * d1 / len(fuori):.1f}%')
dfuori = [r for r in fuori if r['gruppo'] in ('D1', 'D2')]
senza = [r for r in fuori if r['azienda'] not in ('Cadence', 'Synopsys')]
dsenza = [r for r in senza if r['gruppo'] in ('D1', 'D2')]
print(f'D fuori dalla Cina: {len(dfuori)} su {len(fuori)}; senza Cadence e Synopsys: {len(dsenza)} su {len(senza)} = {100 * len(dsenza) / len(senza):.1f}%')
F2, CPU, ING = 15.84, 2.856, 108.22
print(f'S minimo al prezzo 23, w 0,25: {(F2 + 23 + 0.25 * ING) / (CPU + 0.25 * ING):.3f}')
print(f'Vendr 28.000 $/anno: {28000 / 8760:.2f} $/h su 8.760 ore, {28000 / 2000:.2f} $/h su 2.000 ore')
