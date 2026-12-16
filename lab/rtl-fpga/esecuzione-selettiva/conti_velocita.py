"""Forbice di velocità su 8 FPGA rifatta con l'esecuzione selettiva MISURATA e con gli scambi contati per giro.

Cosa si conta: tempo di un ciclo simulato = calcolo x squilibrio / guadagno + scambi per ciclo x tempo di uno scambio.
- squilibrio per giro (revisore giro 3): con gli scambi a giri, ogni giro aspetta l'FPGA più carico in quel giro; sulla
  divisione di KaHyPar a k=8 di Rocket grande la somma sui giri del pezzo più lento è 2,159 volte il lavoro totale / 8
  (MISURATO: base 9330, totale 34569, Struttura di misura.py). Con un solo scambio per ciclo (alternativa D, RepCut) non
  ci sono giri: squilibrio 1, più il 3,81% di logica copiata (RIPORTATO in PIANO-v3 r. 128), quindi 1,0381.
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
SQUILIBRIO_GIRI = Fr(9330) / (Fr(34569) / 8)
COPIA_D = Fr("1.0381")
# (nome, scambi per ciclo, squilibrio); giri MISURATI: Rocket grande k=8: 5 (fase 1) e 6 (oggi); Rocket 32 core k=8: 7;
# Rocket 64 core k=4: 13 (k=8 non misurato) - fase1/risultati/divisore-rocket-*.txt. Lo squilibrio 2,159 è misurato
# solo su Rocket grande e si usa anche per gli altri casi (STIMATO).
CASI = [("conto vecchio, lavoro diviso alla perfezione", 1, Fr(1)),
        ("alternativa D (RepCut, un solo scambio)", 1, COPIA_D),
        # D MISURATO con copia_d.py, M2 peso diviso, k=8: squilibrio = carico massimo / (carico senza copie / 8), la
        # logica copiata è già dentro il carico (risultati/copia_d_rocket_*.txt)
        ("D misurato, Rocket grande", 1, Fr(5572) / (Fr(32565 + 1917 + 87) / 8)),
        ("D misurato, Rocket piccolo", 1, Fr(2487) / (Fr(12477 + 719 + 41) / 8)),
        # D ribilanciato (ribilancia_d.py, risultati/ribilancia_d_rocket_*.txt), carico massimo / (carico senza copie / 8)
        ("D ribilanciato, Rocket grande", 1, Fr(5090) / (Fr(32565 + 1917 + 87) / 8)),
        ("D ribilanciato, Rocket piccolo", 1, Fr(2368) / (Fr(12477 + 719 + 41) / 8))] + \
       [(f"{n} giri, squilibrio per giro", n, SQUILIBRIO_GIRI) for n in (5, 6, 7, 13)] + \
       [(f"{n} giri, se una divisione bilanciasse ogni giro", n, Fr(1)) for n in (5, 6, 7, 13)]


def modo1(g, n, s, q):
    return 1000 / (CALCOLO_US * q / g + n * s) / VERILATOR_KHZ


def modo2(g, n, s, q):
    f_calcolo = Fr(47) * g / q              # kHz
    f_scambio = Fr(1000) / s                # kHz se ci fosse solo uno scambio per ciclo
    return 1 / (1 / f_calcolo + n / f_scambio) / VERILATOR_KHZ


print("nota: 'D ribilanciato' scambia più bit di 'D misurato' (Rocket grande 17.885 contro 14.423 per ciclo, +24%); "
      "qui lo scambio costa lo stesso qualunque sia la dimensione: lo conferma o smentisce il passo 3a")
print(f"squilibrio per giro {float(SQUILIBRIO_GIRI):.3f}; nei casi D si usa solo il guadagno selettivo 1,000 (senza giri non aiuta, revisore giro 4)")
for nome, n, q in CASI:
    for g in ((Fr(1),) if "D" in nome.split(",")[0].split() else (Fr(1), Fr("1.172"), Fr("1.372"))):
        r = []
        for s in (2, 10):
            a, b = modo1(g, n, s, q), modo2(g, n, s, q)
            assert abs(a - b) < Fr(1, 10**9)
            r.append(f"{float(a):.2f}x")
        print(f"{nome}; guadagno selettivo {float(g):.3f}x: {r[0]} con 2 us, {r[1]} con 10 us (due modi uguali)")

# Squilibrio massimo di D per restare a 3x Verilator: modo 1 risolto per q, modo 2 per ricerca binaria.
for s in (2, 10):
    q1 = (1000 / (3 * VERILATOR_KHZ) - s) / CALCOLO_US
    lo, hi = Fr(1, 10), Fr(10)
    for _ in range(80):
        mid = (lo + hi) / 2
        lo, hi = (mid, hi) if modo2(Fr(1), 1, s, mid) > 3 else (lo, mid)
    assert abs(q1 - lo) < Fr(1, 10**6)
    print(f"D: per stare a 3x con {s} us lo squilibrio q deve essere al massimo {float(q1):.3f} (due modi uguali)")

# Tempo massimo di uno scambio perché D ribilanciato (Rocket grande) resti a 3x: forma chiusa e ricerca binaria su modo1.
q_rib = Fr(5090) / (Fr(32565 + 1917 + 87) / 8)
s_chiuso = 1000 / (3 * VERILATOR_KHZ) - CALCOLO_US * q_rib
lo, hi = Fr(0), Fr(100)
for _ in range(80):
    mid = (lo + hi) / 2
    lo, hi = (mid, hi) if modo1(Fr(1), 1, mid, q_rib) > 3 else (lo, mid)
assert abs(s_chiuso - lo) < Fr(1, 10**6)
print(f"D ribilanciato, Rocket grande: resta a 3x se uno scambio costa al massimo {float(s_chiuso):.2f} us (due modi uguali)")
