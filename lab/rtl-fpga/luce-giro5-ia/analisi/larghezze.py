"""Luce giro 5, 16 tile: larghezza vera delle parole di stato toccate a ogni ciclo (T e R), e quanto stato servirebbe
con parole strette (1, 2, 4 o 8 byte per corsia invece di sempre 8), in byte e in righe di cache da 64 byte.
Ricostruisce la posizione in T come Generatore del giro 3 (ingressi, poi registri, poi nodi; nparole(larghezza) parole
ciascuno). R (valori futuri dei registri, vettore Rn) è scritto e riletto tutto in fronte: la larghezza di R[j] è quella
della parola T[x] in "T[x] = R[j]".
Tre disposizioni con parole strette, per blocchi da 8 corsie (una parola da b byte = 8 b byte per blocco):
  ordine di oggi: un vettore per larghezza, le parole nello stesso ordine di T (anche quelle non toccate);
  compatte: un vettore per larghezza con solo le parole toccate, una dopo l'altra (serve rinumerare);
  R sempre compatto (è già denso).
Uso: python3 -I larghezze.py CHIP.fnx CARTELLA_LOTTI"""
import glob
import os
import re
import sys

QUI = os.path.dirname(os.path.abspath(__file__))
R0 = os.path.join(QUI, '..', '..')
sys.path[:0] = [os.path.join(R0, 'luce-giro3', 'lotti'), os.path.join(R0, 'fase1', 'fnxir')]
import fnx as FNX  # noqa: E402
import genera_lotti as G3  # noqa: E402

FASCE = (1, 8, 16, 32, 64)
BYTE = {1: 1, 8: 1, 16: 2, 32: 4, 64: 8}
B = 8          # corsie per blocco
CORSIE = 16


def fascia(b):
    return next(x for x in FASCE if b <= x)


chip, cart = sys.argv[1], sys.argv[2]
f = FNX.leggi_testo(open(chip).read())
bit = []   # bit utili di ogni parola di T
for i in [i for i, _n, _w in f.ingressi] + list(f.regs) + list(f.nodi):
    w = f.larghezze[i]
    for k in range(G3.nparole(w)):
        bit.append(max(1, min(64, w - 64 * k)))
rx = re.compile(rb'T\[(\d+)\]')
rcopia = re.compile(rb'T\[(\d+)\] = R\[(\d+)\];')
rr = re.compile(rb'\bR\[(\d+)\]')
toccate, erre, r_in_t = set(), set(), {}
for nome in glob.glob(os.path.join(cart, 'pezzo_*.cpp')) + glob.glob(os.path.join(cart, 'fronte_*.cpp')):
    testo = open(nome, 'rb').read()
    toccate.update(int(x) for x in rx.findall(testo))
    erre.update(int(x) for x in rr.findall(testo))
    r_in_t.update((int(j), int(t)) for t, j in rcopia.findall(testo))
assert max(toccate) < len(bit), (max(toccate), len(bit))
assert set(r_in_t) == erre, (len(r_in_t), len(erre))
nb = CORSIE // B


def conta(parole):
    n = {x: 0 for x in FASCE}
    for b in parole:
        n[fascia(b)] += 1
    return n


nt, nr = conta(bit[t] for t in toccate), conta(bit[r_in_t[j]] for j in erre)
print(f'NT ricostruito {len(bit)}; parole toccate di T {len(toccate)}; parole di R {len(erre)}')
for x in FASCE:
    print(f'  fino a {x:2d} bit: T {nt[x]} ({100 * nt[x] / len(toccate):.1f}%), R {nr[x]} ({100 * nr[x] / len(erre):.1f}%)')
mb = lambda byte_per_corsia: byte_per_corsia * CORSIE / 1e6  # noqa: E731
t_ora, r_ora = 8 * len(toccate), 8 * len(erre)
t_str = sum(nt[x] * BYTE[x] for x in FASCE)
r_str = sum(nr[x] * BYTE[x] for x in FASCE)
print(f'byte con {CORSIE} corsie: oggi T {mb(t_ora):.1f} MB + R {mb(r_ora):.1f} MB = {mb(t_ora + r_ora):.1f} MB; '
      f'parole strette T {mb(t_str):.1f} MB + R {mb(r_str):.1f} MB = {mb(t_str + r_str):.1f} MB '
      f'({100 * (t_str + r_str) / (t_ora + r_ora):.0f}%)')
# righe di cache da 64 B per blocco di B corsie, poi per tutti i blocchi
righe_ora = len(toccate) * nb + len(erre) * nb          # oggi una parola = 8 x 8 = 64 B = una riga
pos, posto = {x: 0 for x in FASCE}, {}
for t, b in enumerate(bit):
    x = fascia(b)
    posto[t] = (x, pos[x])
    pos[x] += 1
linee = set()
for t in toccate:
    x, p = posto[t]
    linee.add((x, p * B * BYTE[x] // 64))
righe_ordine = len(linee) * nb
righe_r = sum(-(-nr[x] * B * BYTE[x] // 64) for x in FASCE) * nb
righe_compatte = sum(-(-nt[x] * B * BYTE[x] // 64) for x in FASCE) * nb
for nome, rt in (('oggi (T e R da 64 B)', righe_ora - len(erre) * nb), ('strette, ordine di oggi', righe_ordine),
                 ('strette, compatte', righe_compatte)):
    rrig = len(erre) * nb if nome.startswith('oggi') else righe_r
    print(f'righe di cache con {CORSIE} corsie, {nome}: T {rt} ({rt * 64 / 1e6:.1f} MB) + R {rrig} '
          f'({rrig * 64 / 1e6:.1f} MB) = {(rt + rrig) * 64 / 1e6:.1f} MB')
# B = 4 (come oggi, parole da 8 byte): una parola è 32 byte per blocco, mezza riga; le parole toccate sono sparse
righe_b4 = len({t // 2 for t in toccate}) * (CORSIE // 4)
print(f'righe di cache con {CORSIE} corsie e B = 4 (parole da 8 byte): T {righe_b4} ({righe_b4 * 64 / 1e6:.1f} MB) + R '
      f'{len(erre) * 32 * (CORSIE // 4) // 64} ({len(erre) * 32 * (CORSIE // 4) / 1e6:.1f} MB)')
