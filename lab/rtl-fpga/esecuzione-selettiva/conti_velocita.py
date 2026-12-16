"""Forbice di velocità su 8 FPGA rifatta con l'esecuzione selettiva MISURATA e con gli scambi contati per giro.

Cosa si conta: tempo di un ciclo simulato = calcolo / guadagno + scambi per ciclo x tempo di uno scambio.
- calcolo: 21,3 us = ciclo a 47 kHz, tetto medio di tetti_fase2.py senza scambi (STIMATO, ceo-review-39x-contro-3x.md);
- guadagno dell'esecuzione selettiva (MISURATO su Rocket grande, metodo 2b, risultati/risultato_rocket_grande.txt, non su
  lr10): 1,00 (nessuno), 1,172 (k=8, la stessa divisione da cui vengono gli scambi) e 1,372 (k=256, più vicino ai core);
- scambi per ciclo = giri (a_pezzi.py: giri = 1 + attraversamenti; uno scambio per attraversamento più uno al fronte;
  dopo l'ultimo giro di valutazione non resta niente da scambiare, revisore giro 1), con i giri a k=8 (un pezzo per FPGA): 5-6 su Rocket grande (MISURATO: 5 in fase 1 su un FIRRTL precedente con peso 37.297, 6 oggi su quello rigenerato con peso 34.569, confermato da prova_divisore.py), quindi 5-6 scambi; su lr10 non misurato; con più core i giri crescono (7 a 32 core, 13 a 64 core già a k=4);
- tempo di uno scambio FPGA -> memoria dell'host -> FPGA: 2-10 us (STIMATO, PIANO-v3 r. 59);
- Verilator migliore su lr10: 9,27 kHz (RIPORTATO in tetti_fase2.py).
Due modi indipendenti: (1) somma dei tempi in microsecondi; (2) frequenze combinate come resistenze in serie
(1/f = 1/f_calcolo + n/f_scambio), con le frequenze in kHz.
"""
from fractions import Fraction as Fr

VERILATOR_KHZ = Fr("9.27")
CALCOLO_US = Fr(1000) / 47   # 47 kHz
N_SCAMBI = (5, 6, 7, 13)  # giri MISURATI: Rocket grande k=8: 5 (fase 1) e 6 (oggi); Rocket 32 core k=8: 7;
# Rocket 64 core k=4: 13 (k=8 non misurato, i giri crescono con k) - fase1/risultati/divisore-rocket-*.txt

def modo1(g, n, s):
    return 1000 / (CALCOLO_US / g + n * s) / VERILATOR_KHZ

def modo2(g, n, s):
    f_calcolo = Fr(47) * g                  # kHz
    f_scambio = Fr(1000) / s                # kHz se ci fosse solo uno scambio per ciclo
    return 1 / (1 / f_calcolo + n / f_scambio) / VERILATOR_KHZ

for n in (1, 3) + N_SCAMBI:  # 3: esempio con meno giri tra FPGA
    for g in (Fr(1), Fr("1.172"), Fr("1.372")):
        for s in (2, 10):
            a, b = modo1(g, n, s), modo2(g, n, s)
            assert abs(a - b) < Fr(1, 10**9)
            print(f"scambi per ciclo {n}, guadagno {float(g):.3f}x, scambio {s} us: {float(a):.2f}x Verilator "
                  f"(due modi uguali)")
