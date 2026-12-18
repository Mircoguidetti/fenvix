#!/usr/bin/env python3
"""Punto 6: per ogni gruppo, quanto spende oggi il cliente per fare i cicli di UN'ORA della nostra f2.48xlarge, contro
quanto spende con noi; se ci guadagna. Uso: python3 -I calcoli/costo.py > calcoli/uscita_costo.txt
Secondo modo indipendente (conto per singolo test, in awk): calcoli/costo.awk.

Ingressi (etichetta fra parentesi; fonti nel documento MERCATO.md):
  F2 = 15,84 $/h, f2.48xlarge Virginia (RIPORTATO, PIANO-v4/PREZZI.md)
  prezzo nostro P: 0, 11, 23, 35 $/h (STIMATO, PREZZI.md §4.1)
  CPU = 2,856 $/h, c7i.16xlarge 32 core (RIPORTATO, PREZZI.md); un core = CPU/32
  ingegnere = 108,22 $/h; w = parte dell'attesa che è lavoro perso: 0; 0,1; 0,25; 0,5 (STIMATO, PREZZI.md §3.1-3.2)
  S = nostra velocità / miglior Verilator multithread. Banco Verilator nativo: 3 (traguardo, PIANO-v4), 1,94 e 2,32
      (stima fase 2, PREZZI.md); banco cocotb: 1,25 e 2,3; banco UVM: 1,4 e 2,1 (STIMA.md, STIMATO)
  q1 = velocità commerciale a 1 core / Verilator a 1 thread (calcoli/uscita_velocita.txt): GEM media 3,200 e
      peggiore per noi 24,259 (RIPORTATO); Snyder 0,233-0,417 ed ESSENT media 0,284 (thread di Verilator non detti
      nelle fonti: trattati come 1 thread, STIMATO).
  G = miglior Verilator multithread / Verilator 1 thread. S è misurato contro il miglior Verilator multithread su lr10
      (9,27 kHz) e lì G = 9,27 / 0,45 = 20,6 (RIPORTATO, Parendi tab. 3, letto da lab/rtl-fpga/dati/parendi_tab3.csv):
      è il G coerente con S. Prova di sensibilità: G = 2,296, media di GEM con 8 thread (chip che scalano poco).
  S_c = nostra velocità / commerciale a 1 core, ciclo per ciclo, con il banco UVM a tempo fisso (modello di
      testbench-clienti/velocita.py): tempo di un ciclo oggi = T_VER×G/q1 + b; con noi = T_NOI + b + RT, dove
      T_VER = 1/9,27 kHz e T_NOI = 1/27,8 kHz (lr10), b = s/(1−s)×T_VER il banco UVM (s = 20% o 50% del tempo
      totale di Verilator, STIMA.md) e RT = 0 o 10 µs il viaggio host-FPGA. I due estremi (s 20%, RT 0) e (s 50%,
      RT 10) danno S = 2,14 e 1,40 contro Verilator multithread, come STIMA.md. Il banco costa uguale nel simulatore
      commerciale e da noi (STIMATO: nessuna fonte pubblica misura un banco UVM nei due simulatori); prova di
      sensibilità: banco veloce come il chip nel commerciale, b/q1 su tutti e due i lati.
      (Il giro 1 usava S_c = S×G/q1, che moltiplicava per G anche il banco: corretto al giro 2.)
  Motore: traguardo 27,8 kHz (3× il miglior Verilator di lr10) e stima della fase 2, 1,94× e 2,32× (PREZZI.md):
      T_NOI = T_VER / 3, / 1,94 o / 2,32 (giro 3).
  q1 per design grandi: media di GEM sul solo OpenPiton8 (5,5 milioni di porte), 12,046 (calcoli/uscita_velocita.txt);
      con il G che GEM misura su OpenPiton8 (8 thread / 1 thread, 3,373) in una riga a parte (giro 4).
  L = licenza per ora di lavoro: 0 (il cliente non risparmia licenze), 3× e 5× il costo del core (rapporto AWS,
      RIPORTATO, applicato al core: STIMATO), 2,40 $/h (DSim in cloud 2018, DICHIARATO)
Formula (gruppi A e B, come PREZZI.md): valore V = S×CPU + (S−1)×w×ingegnere; il cliente guadagna se V > F2 + P.
Formula (gruppo C, simulatore commerciale a 1 core), due casi (giro 3):
  Piano B della fase 5 (il banco gira nel simulatore del cliente, che tiene accesa UNA licenza per tutta l'ora di f2):
      V = S_c×(core + L) + (S_c−1)×w×ingegnere − L; regressione (w = 0): guadagna se la licenza costa più di
      L* = (F2 + P − S_c×core)/(S_c − 1), solo se S_c > 1.
  Strada principale (banco su Verilator, nessuna licenza con noi): V = S_c×(core + L) + (S_c−1)×w×ingegnere;
      L* = (F2 + P)/S_c − core."""
F2, CPU, ING = 15.84, 2.856, 108.22
CORE = CPU / 32
W = [0, 0.1, 0.25, 0.5]

def v_ab(s, w):
    return s * CPU + (s - 1) * w * ING

def v_c(sc, w, l):
    return sc * (CORE + l) + (sc - 1) * w * ING

print('== Gruppi A e B (oggi Verilator): prezzo massimo che il cliente può pagarci = V - F2, $/h; guadagno netto al prezzo medio 23')
print('S;' + ';'.join(f'max_w{w};netto23_w{w}' for w in W))
for nome, s in [('cocotb basso', 1.25), ('fase2 basso', 1.94), ('cocotb alto', 2.3), ('fase2 alto', 2.32), ('traguardo', 3)]:
    print(f'{s} ({nome});' + ';'.join(f'{v_ab(s, w) - F2:.2f};{v_ab(s, w) - F2 - 23:.2f}' for w in W))
print(f'pareggio a prezzo 0 e w=0: S = F2/CPU = {F2 / CPU:.2f}')

import csv, os
lr10 = [r for r in csv.reader(open(os.path.dirname(os.path.abspath(__file__)) + '/../../dati/parendi_tab3.csv'))
        if r and r[0] == 'lr10'][0]
G_LR10 = float(lr10[2]) / float(lr10[1])
GS = [('lr10 (coerente con S)', G_LR10), ('GEM 8 thread (sensibilita)', 2.296)]
Q = [('GEM media', 3.200), ('GEM peggiore', 24.259), ('Snyder alto', 0.417), ('Snyder basso', 0.233),
     ('ESSENT media', 0.284)]
L = [('L0', 0.0), ('AWS3x', 3 * CORE), ('AWS5x', 5 * CORE), ('DSim', 2.40)]
print()
print(f'G lr10 = {G_LR10:.3f}')
T_VER = 1e6 / 9270
MOTORI = [('traguardo 27,8 kHz', 27800 / 9270), ('fase 2 basso 1,94x', 1.94), ('fase 2 alto 2,32x', 2.32)]
UVM = [('UVM 50% RT10', 0.5, 10.0), ('UVM 20% RT0', 0.2, 0.0)]
Q.append(('GEM OpenPiton8', 12.046))

def s_c(g, q, s, rt, motore=27800 / 9270, banco_q=False):
    b = s / (1 - s) * T_VER
    if banco_q:
        b = b / q
    return (T_VER * g / q + b) / (T_VER / motore + b + rt)

def v_b(sc, w, l):  # Piano B: una licenza resta accesa con noi
    return v_c(sc, w, l) - l

def lstar_b(sc, p):
    return f'{(F2 + p - sc * CORE) / (sc - 1):.2f}' if sc > 1 else 'mai'

print('S contro Verilator multithread negli stessi scenari (motore al traguardo): ' + '; '.join(
    f'{n} {(T_VER + s / (1 - s) * T_VER) / (1e6 / 27800 + s / (1 - s) * T_VER + rt):.2f}' for n, s, rt in UVM))
print('== Gruppo C (oggi simulatore commerciale a 1 core), DOPO la fase 5, motore al traguardo, w = 0,25.')
print('   Prezzo massimo V - F2 con il Piano B (licenza accesa anche con noi); L* Piano B e L* strada Verilator')
print('scenario;G;q1;S_c;' + ';'.join(n for n, _ in L) + ';LstarB_P0;LstarB_P23;LstarV_P0;LstarV_P23')
for gn, g in GS:
    for un, s, rt in UVM:
        for qn, q in Q:
            sc = s_c(g, q, s, rt)
            print(f'{un};{gn} {g:.3f};{qn} {q};{sc:.2f};' + ';'.join(f'{v_b(sc, 0.25, l) - F2:.2f}' for _, l in L)
                  + f';{lstar_b(sc, 0)};{lstar_b(sc, 23)};{F2 / sc - CORE:.2f};{(F2 + 23) / sc - CORE:.2f}')
print('== Gruppo C con il motore della stima di fase 2 (S_c e prezzo massimo con L = 0, w = 0,25), GEM media e OpenPiton8')
for mn, m in MOTORI[1:]:
    for gn, g in GS:
        for un, s, rt in UVM:
            for qn, q in [Q[0], Q[-1]]:
                sc = s_c(g, q, s, rt, m)
                print(f'{mn};{un};{gn} {g:.3f};{qn} {q};S_c {sc:.2f};max {v_b(sc, 0.25, 0) - F2:.2f}')
print('OpenPiton8 con il suo G di GEM (8 thread / 1 thread = 3,373, calcoli/uscita_velocita.txt), traguardo, L = 0: ' + '; '.join(
    f'{un} S_c {s_c(3.373, 12.046, s, rt):.2f} max {v_b(s_c(3.373, 12.046, s, rt), 0.25, 0) - F2:.2f}' for un, s, rt in UVM))
print('sensibilita, banco b/q1 su tutti e due i lati (G lr10, GEM media, traguardo): ' + '; '.join(
    f'{un} S_c {s_c(G_LR10, 3.2, s, rt, banco_q=True):.2f}' for un, s, rt in UVM))
print('Lstar = licenza minima per ora di lavoro perché in regressione (w = 0) il cliente non perda, a prezzo 0 e 23 (B = Piano B, V = strada Verilator)')
print(f'riferimenti: core c7i {CORE:.4f} $/h; AWS 3x-5x = {3 * CORE:.2f}-{5 * CORE:.2f} $/h; DSim 2018 2,40 $/h')
w0 = 0.25
# pareggio a L = 0, w = 0,25: S_c*(CORE) + (S_c-1)*w*ING = F2  ->  S_c = (F2 + w*ING)/(CORE + w*ING)
print(f'pareggio S_c (L=0, w=0,25, prezzo 0) = {(F2 + w0 * ING) / (CORE + w0 * ING):.2f}; al prezzo 23 = {(F2 + 23 + w0 * ING) / (CORE + w0 * ING):.2f}')
