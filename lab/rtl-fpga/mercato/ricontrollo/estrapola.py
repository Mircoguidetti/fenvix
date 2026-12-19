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
# Soglia (revisione gstack giro 1): quante delle D1 dovrebbero usare Verilator (e non essere C1) perché C1 / (A+B)
# scenda sotto 2? Caso peggiore per il Piano B: ogni D1 con Verilator va in A+B, ogni altra D1 non va in C1.
for x in range(d1 + 1):
    if c1 / (ab + x) < 2:
        print(f'C1 / (A+B) sotto 2 solo se almeno {x} delle {d1} D1 usano Verilator e nessuna D1 è C1 '
              f'(tasso di oggi {100 * ab / n:.1f}%)')
        break
