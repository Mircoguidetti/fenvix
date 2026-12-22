#!/usr/bin/env python3
# Modo 1 contro modo 3 nelle stesse ripetizioni (corse alternate, giro 3): per ogni ripetizione B = variante UVM meno
# variante base, con il chip in Verilator (rtl) e con il guscio senza motore (rip); poi mediane, rapporto B3/B1 e
# velocità su lr10 con la formula di analisi_agenti.py. Rifatto in analisi_alterna.awk.
# Uso: python3 -I analisi_alterna.py misure_alterna.csv
import csv, statistics, sys
CICLI = 621533; T_VER = 1e6 / 9270; T_NOI = 1e6 / 27800
ATTESA = {'1': '25f95a66e5a3a271', '8': '00ef9d4098959b85'}
righe = list(csv.DictReader(open(sys.argv[1])))
buone = [r for r in righe if r['esito'] == 'OK' and int(r['cicli']) == CICLI and r['impronta'] == ATTESA[r['agenti']]]
print(f'{len(buone)} corse valide su {len(righe)}')
t = {(r['agenti'], r['variante'], r['ripetizione']): float(r['secondi']) / CICLI * 1e6 for r in buone}
for n in sorted({r['agenti'] for r in buone}, key=int):
    rip = sorted({r['ripetizione'] for r in buone if r['agenti'] == n}, key=int)
    for u in ('uvm17', 'uvm20'):
        b1 = [t[n, f'rtl-{u}', k] - t[n, 'rtl-base', k] for k in rip]
        b3 = [t[n, f'rip-{u}', k] - t[n, 'rip-base', k] for k in rip]
        q = [y / x for x, y in zip(b1, b3)]
        m1, m3 = statistics.median(b1), statistics.median(b3)
        v3 = ' / '.join(f'{(T_VER + m1) / (T_NOI + m3 + rt):.2f}' for rt in (0, 2, 10))
        v1 = ' / '.join(f'{(T_VER + m1) / (T_NOI + m1 + rt):.2f}' for rt in (0, 2, 10))
        print(f'N={n} {u}: {len(rip)} ripetizioni; B modo 1 mediana {m1:.2f} us (da {min(b1):.2f} a {max(b1):.2f}), '
              f'B modo 3 mediana {m3:.2f} us (da {min(b3):.2f} a {max(b3):.2f}); B3/B1 per ripetizione da '
              f'{min(q):.3f} a {max(q):.3f}, mediana {statistics.median(q):.3f}; velocità lr10 RT 0/2/10 us: '
              f'modo 3 {v3}, modo 1 {v1}')
