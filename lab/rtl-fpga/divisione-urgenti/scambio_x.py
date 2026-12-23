"""Scambio X e trasporto da provare sull'RTL per una divisione del chip (PIANO.md §3, passo 6): trasporto di fase3a/conto/otto.py sulla matrice delle
parole di prepara_corta.py, più la consegna dentro la macchina di quota-scambio (788 cicli col lento, 810 col veloce) in proporzione alle
parole che arrivano nella FPGA che ne riceve di più (oggi 2.666). L'RTL prova il trasporto più quello che costano 9 lotti per coppia invece di uno
(oggi 2.032 e 982 invece di 1.878 e 890).

Uso: python3 scambio_x.py CARTELLA/prepara.txt     → X e trasporto RTL, lento e veloce
"""
import math
import os
import subprocess
import sys
import tempfile

F3 = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'fase3a')
righe = [r for r in open(sys.argv[1]) if r.startswith(('vcpl', 'coppie_da_'))]
m = [list(map(int, r.split()[1:])) for r in righe if r.startswith('coppie')]
with tempfile.NamedTemporaryFile('w', suffix='.txt') as f:
    f.writelines(righe)
    f.flush()
    u = subprocess.run([sys.executable, 'conto/otto.py', 'risultati/corsa-21-12.txt', 'risultati/taratura.txt', '--matrice', f.name], cwd=F3, capture_output=True, text=True)
tx = next(r for r in u.stdout.splitlines() if r.startswith('TX_NS')).split()[1:]
veloce, lento = (math.ceil(float(t) / 4) for t in tx)                       # 250 MHz
arriva = max(map(sum, zip(*m)))
for nome, t, oggi, consegna, rtl in (('lento', lento, 1878, 788, 2032), ('veloce', veloce, 890, 810, 982)):
    c = math.ceil(consegna * arriva / 2666)
    print(f'{nome} X {t + c} RTL {t + rtl - oggi} (trasporto {t}, consegna {c}, parole {sum(map(sum, m))}, al più {arriva} in arrivo e {max(map(sum, m))} in uscita)')
