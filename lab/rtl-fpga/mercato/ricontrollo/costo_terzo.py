#!/usr/bin/env python3
"""Ricontrollo 19/12/2026: terzo modo, scritto da zero, per 7 numeri del conto del costo di MERCATO.md §6
(i due modi esistenti sono calcoli/costo.py e calcoli/costo.awk; 2,203 è in calcoli/uscita_piccoli.txt).
Ingressi come in MERCATO.md §6: f2 15,84 $/h; c7i.16xlarge 2,856 $/h (32 core); ingegnere 108,22 $/h; w 0,25;
miglior Verilator lr10 9,27 kHz e 1 thread 0,45 kHz (G 20,6); traguardo 27,8 kHz; GEM media q1 3,20.
Uso: python3 -I ricontrollo/costo_terzo.py"""
F2, C7, ING, W = 15.84, 2.856, 108.22, 0.25
core = C7 / 32
# gruppi A e B: il cliente risparmia S ore di CPU e (S-1) ore di attesa pesate w, per ogni ora di f2
print(f'prezzo massimo S=3 w=0,25: {3 * C7 + 2 * W * ING - F2:.2f}')
print(f'pareggio in regressione (w=0, prezzo 0): S = {F2 / C7:.2f}')
# S che regge il prezzo medio 23: S*C7 + (S-1)*W*ING = F2 + 23
print(f'S per il prezzo medio 23 (w=0,25): {(F2 + 23 + W * ING) / (C7 + W * ING):.3f}')
# gruppo C, pareggio con L = 0
for p in (0, 23):
    print(f'pareggio S_c prezzo {p}: {(F2 + p + W * ING) / (core + W * ING):.2f}')
# S_c: un ciclo oggi = chip nel commerciale + banco; con noi = chip nel motore + banco + viaggio
tver = 1 / 9.27e3                      # s per ciclo del miglior Verilator
g = 9.27 / 0.45
for s, rt in ((0.5, 10e-6), (0.2, 0.0)):
    b = s / (1 - s) * tver
    oggi = tver * g / 3.20 + b
    noi = 1 / 27.8e3 + b + rt
    print(f'S_c banco {int(s * 100)}% viaggio {rt * 1e6:.0f} us: {oggi / noi:.2f}')
