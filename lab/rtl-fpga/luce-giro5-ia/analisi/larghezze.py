"""Luce giro 5, 16 tile: larghezza vera delle parole di T toccate a ogni ciclo, e quanti byte servirebbero con parole
strette (1, 2, 4 o 8 byte per corsia invece di sempre 8). Ricostruisce la posizione in T come Generatore del giro 3
(ingressi, poi registri, poi nodi; nparole(larghezza) parole ciascuno). Uso:
python3 -I larghezze.py CHIP.fnx CARTELLA_LOTTI"""
import glob
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
R = os.path.join(QUI, '..', '..')
sys.path[:0] = [os.path.join(R, 'luce-giro3', 'lotti'), os.path.join(R, 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
import genera_lotti as G3  # noqa: E402

chip, cart = sys.argv[1], sys.argv[2]
f = FNX.leggi_testo(open(chip).read())
bit = []   # bit utili di ogni parola di T
for i in [i for i, _n, _w in f.ingressi] + list(f.regs) + list(f.nodi):
    w = f.larghezze[i]
    for k in range(G3.nparole(w)):
        bit.append(max(1, min(64, w - 64 * k)))
rx = re.compile(rb'T\[(\d+)\]')
toccate = set()
for nome in glob.glob(os.path.join(cart, 'pezzo_*.cpp')) + glob.glob(os.path.join(cart, 'fronte_*.cpp')):
    toccate.update(int(x) for x in rx.findall(open(nome, 'rb').read()))
assert max(toccate) < len(bit), (max(toccate), len(bit))
fasce = {1: 0, 8: 0, 16: 0, 32: 0, 64: 0}
for t in toccate:
    b = bit[t]
    fasce[next(x for x in fasce if b <= x)] += 1
byte_ora = 8 * len(toccate)
byte_stretti = sum(n * {1: 1, 8: 1, 16: 2, 32: 4, 64: 8}[x] for x, n in fasce.items())
print(f'NT ricostruito {len(bit)}; parole toccate {len(toccate)}')
for x, n in fasce.items():
    print(f'  fino a {x:2d} bit: {n} parole ({100 * n / len(toccate):.1f}%)')
print(f'byte per corsia toccati a ogni ciclo: ora {byte_ora / 1e6:.2f} MB, con parole strette {byte_stretti / 1e6:.2f} MB '
      f'({100 * byte_stretti / byte_ora:.0f}%); con 16 corsie: ora {16 * byte_ora / 1e6:.1f} MB, '
      f'strette {16 * byte_stretti / 1e6:.1f} MB')
