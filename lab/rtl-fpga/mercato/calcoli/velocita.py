#!/usr/bin/env python3
"""Punto 4: quanto va un simulatore commerciale rispetto a Verilator sugli stessi chip, dalle tabelle degli articoli.
Uso: python3 -I calcoli/velocita.py
Legge dati/velocita-commerciale-verilator.csv (GEM, DAC 2025: Hz simulati; commerciale a 1 core, Verilator a 1 e 8 thread)
e dati/tempi-commerciale-verilator.csv (ESSENT, DAC 2020: secondi; l'articolo NON dice quanti thread usano Verilator e
CommVer: qui li tratto come 1 thread, STIMATO, perché ESSENT stesso è a un thread; BSG: un solo test, banco scritto per VCS).
Cosa si conta, per ogni riga: q1 = velocità commerciale / Verilator 1 thread; q8 = commerciale / Verilator 8 thread
(solo GEM, dove c'è); e il rapporto Verilator 8 / Verilator 1 di GEM, che serve per portare ESSENT da 1 a 8 thread.
Per ogni fonte: minimo, media geometrica, massimo. Tutto RIPORTATO (numeri delle tabelle), le medie sono calcolate."""
import csv, math, os
D = os.path.dirname(os.path.abspath(__file__)) + '/../dati/'

def riassunto(nome, xs):
    g = math.exp(sum(math.log(x) for x in xs) / len(xs))
    print(f'{nome};{len(xs)};{min(xs):.3f};{g:.3f};{max(xs):.3f}')
    return g

print('misura;righe;minimo;media_geometrica;massimo')
gem = list(csv.DictReader(open(D + 'velocita-commerciale-verilator.csv'), delimiter=';'))
q1 = [float(r['commerciale_hz']) / float(r['verilator1_hz']) for r in gem]
q8 = [float(r['commerciale_hz']) / float(r['verilator8_hz']) for r in gem if r['verilator8_hz']]
v8v1 = [float(r['verilator8_hz']) / float(r['verilator1_hz']) for r in gem if r['verilator8_hz']]
riassunto('GEM commerciale/Verilator1', q1)
riassunto('GEM commerciale/Verilator1 senza NVDLA (Verilator 3.912 vecchio)',
          [float(r['commerciale_hz']) / float(r['verilator1_hz']) for r in gem if r['design'] != 'NVDLA'])
for d in sorted({r['design'] for r in gem}):
    riassunto(f'GEM commerciale/Verilator1 design {d}',
              [float(r['commerciale_hz']) / float(r['verilator1_hz']) for r in gem if r['design'] == d])
for d in sorted({r['design'] for r in gem if r['verilator8_hz']}):
    riassunto(f'GEM Verilator8/Verilator1 design {d}',
              [float(r['verilator8_hz']) / float(r['verilator1_hz']) for r in gem if r['design'] == d and r['verilator8_hz']])
g8 = riassunto('GEM commerciale/Verilator8', q8)
gv = riassunto('GEM Verilator8/Verilator1', v8v1)

ess = [r for r in csv.DictReader(open(D + 'tempi-commerciale-verilator.csv'), delimiter=';') if r['fonte'].startswith('ESSENT')]
qe = [float(r['verilator_s']) / float(r['commerciale_s']) for r in ess]   # velocità = 1/tempo
ge = riassunto('ESSENT commerciale/Verilator1', qe)
print(f'ESSENT commerciale/Verilator8 STIMATO (q1 ESSENT / (V8/V1 di GEM), thread di ESSENT non detti);{len(qe)};'
      f'{min(qe) / gv:.3f};{ge / gv:.3f};{max(qe) / gv:.3f}')
bsg = [r for r in csv.DictReader(open(D + 'tempi-commerciale-verilator.csv'), delimiter=';') if r['fonte'].startswith('BSG')][0]
print(f"BSG commerciale/Verilator (banco scritto per VCS);1;{float(bsg['verilator_s']) / float(bsg['commerciale_s']):.3f};;")
print('SNYDER commerciale/Verilator (DICHIARATO, autore di Verilator, slide);1;0.233;;0.417')
