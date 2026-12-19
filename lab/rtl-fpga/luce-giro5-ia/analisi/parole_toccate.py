"""Luce giro 5, 16 tile: quante parole distinte di T (stato dei lotti) il codice generato tocca a ogni ciclo.
Conta gli indici T[n] che compaiono in pezzo_*.cpp (eval) e fronte_*.cpp (fronte) di una cartella di lotti.
Uso: python3 -I parole_toccate.py CARTELLA_LOTTI NT"""
import glob
import os
import re
import sys

cart, nt = sys.argv[1], int(sys.argv[2])
rx = re.compile(rb'T\[(\d+)\]')
eval_, fronte = set(), set()
for nome in glob.glob(os.path.join(cart, '*.cpp')):
    base = os.path.basename(nome)
    dove = eval_ if base.startswith('pezzo_') else fronte if base.startswith('fronte_') else None
    if dove is None:
        continue
    dove.update(int(x) for x in rx.findall(open(nome, 'rb').read()))
tutte = eval_ | fronte
for nome, s in (('eval', eval_), ('fronte', fronte), ('tutte', tutte)):
    print(f'{nome}: {len(s)} parole distinte su NT {nt} ({100 * len(s) / nt:.1f}%), per blocco da 8 corsie '
          f'{len(s) * 64 / 1e6:.1f} MB (NT intero {nt * 64 / 1e6:.1f} MB)')
