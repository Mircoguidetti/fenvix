"""Parole strette: stato toccato a ogni ciclo, contato in due modi indipendenti.
1. Dal codice generato: ogni posto T1/T2/T4/T8 (fuori, assoluto) e Tt1/Tt2/Tt4/Tt8 (tile, relativo, moltiplicato per
   il numero dei tile) che compare in un file .cpp; byte = posti x larghezza (1, 2, 4, 8) x corsie. In righe di cache:
   un blocco di 8 corsie occupa 8, 16, 32 o 64 byte, quindi una riga da 64 byte tiene 8, 4, 2 o 1 posti.
2. Dalla dimensione dei vettori dichiarata in lotti.h (NT1, NT2, NT4, NT8): tutto lo stato allocato.
Se i due numeri sono uguali, ogni posto allocato è toccato dal codice (nessun posto inutile).
Uso: python3 -I stato_toccato.py CARTELLA_STRETTE [CORSIE]"""
import glob
import json
import os
import re
import sys

cart = sys.argv[1]
corsie = int(sys.argv[2]) if len(sys.argv) > 2 else 16
info = json.load(open(os.path.join(cart, 'info.json')))
nt = info['tile']
rx = re.compile(rb'\b(Tt|T)(1|2|4|8)\[(\d+)\]')
fuori = {c: set() for c in '1248'}
tile = {c: set() for c in '1248'}
for nome in glob.glob(os.path.join(cart, '*.cpp')):
    if os.path.basename(nome) == 'banco.cpp':
        continue
    for a, c, q in rx.findall(open(nome, 'rb').read()):
        (tile if a == b'Tt' else fuori)[c.decode()].add(int(q))
testa = open(os.path.join(cart, 'lotti.h')).read()
NT = {c: int(re.search(rf'NT{c} = (\d+);', testa).group(1)) for c in '1248'}
base0 = {c: info['fuori'][c] for c in '1248'}
S = {c: info['parole_tile'][c] for c in '1248'}
print(f'cartella {cart}, {nt} tile, {corsie} corsie')
tot1 = tot2 = righe = 0
for c in '1248':
    # i posti assoluti dentro le regioni dei tile (porte.cpp, reset) contano come posti dei tile
    f_ass = {q for q in fuori[c] if q < base0[c]}
    t_ass = {(q - base0[c]) % S[c] for q in fuori[c] if q >= base0[c]} if S[c] else set()
    t_rel = tile[c] | t_ass
    posti = len(f_ass) + nt * len(t_rel)
    tot1 += posti * int(c) * corsie
    tot2 += NT[c] * int(c) * corsie
    righe += -(-posti * int(c) * 8 // 64) * (corsie // 8)
    print(f'  {c} byte: posti nel codice {posti} (fuori {len(f_ass)}, per tile {len(t_rel)}), allocati NT{c} = {NT[c]}')
print(f'modo 1 (codice): {tot1 / 1e6:.2f} MB; modo 2 (allocato): {tot2 / 1e6:.2f} MB; '
      f'righe di cache (codice) {righe} = {righe * 64 / 1e6:.2f} MB')
