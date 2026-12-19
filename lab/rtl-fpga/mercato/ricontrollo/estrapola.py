#!/usr/bin/env python3
"""Ricontrollo 19/12/2026: se le 99 aziende D1 fuori dalla Cina (nessuna fonte) avessero gli stessi tassi delle 118
fuori dalla Cina con almeno una fonte, quante finirebbero in A+B (Verilator) e in C1 (UVM o simulatore a pagamento)?
STIMATO: chi ha una fonte pubblica è di solito più grande e più visibile, quindi i tassi possono non valere per D1.
Uso (da lab/rtl-fpga/mercato): python3 -I ricontrollo/estrapola.py"""
import csv
g = [r for r in csv.DictReader(open('dati/gruppi-per-azienda.csv'), delimiter=';') if r['zona'] == 'fuori']
con_fonte = [r for r in g if r['gruppo'] != 'D1']
d1 = len(g) - len(con_fonte)
ab = sum(r['gruppo'] in ('A', 'B') for r in con_fonte)
a = sum(r['gruppo'] == 'A' for r in con_fonte)
c1 = sum(r['gruppo'] == 'C1' for r in con_fonte)
c1s = sum(r['gruppo'] == 'C1' and r['emulatore'] != '1' and r['fpga'] != '1' for r in con_fonte)
n = len(con_fonte)
print(f'fuori dalla Cina: {len(g)}; con fonte {n}; D1 {d1}')
for nome, k in [('A+B', ab), ('A', a), ('C1', c1), ('C1 senza emulatore ne FPGA', c1s)]:
    print(f'{nome}: oggi {k} su {n} ({100 * k / n:.1f}%); con D1 agli stessi tassi {k + d1 * k / n:.1f}')
print(f'rapporto C1 / (A+B): {c1 / ab:.2f}; C1 senza emulatore / A: {c1s / a:.2f}')
