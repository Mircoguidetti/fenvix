# Ordine nuovo deciso da Mirco il 17/12/2026: dopo il guscio, prima UVM e poi cocotb (STIMATO).
# Conta: ore di lavoro sul modello C++ che stanno nel margine della fase 5 (prima della prova finale),
# con l'ordine vecchio (G0-K2 cocotb) e con l'ordine nuovo (G0-G4 + U0, U3-U5 UVM), e le ore di cocotb
# spostate dopo la prova finale (fase 5b). Ore da docs/rtl-fpga/testbench-clienti/STIMA.md §3 e §4 e
# PIANO-v4 (parte 1 del "corri da solo"). Giorni in due modi: 8 h = 1 giorno, o il ritmo della fase 2
# (66 h per 33,5 giorni del piano, come lab/rtl-fpga/testbench-clienti/calendario_tre_passi.py).
# Uso: python3 -I margine.py
MARGINE_F5 = 13.5
RITMO = 33.5 / 66
G = {"G0": (6, 10), "G1-G2": (11, 17), "G3": (10, 15), "G4": (6, 10)}
U = {"U0": (6, 10), "U3": (5, 8), "U4": (3, 5), "U5": (12, 20)}
UG3 = {"U5b": (6, 10)}   # prove UVM per ogni caso di G3: come K2 in STIMA.md §3 (revisore giro 1, MEDIO 1)
K = {"K1-K2": (9, 15)}
K0 = (2, 3)        # prova cocotb 2.0 sul guscio gia' fatto (la parte cocotb di G0), stima nuova
PARTE1 = (6, 10)
def somma(*ds):
    return tuple(sum(d[k][i] for d in ds for k in d) for i in (0, 1))
def stampa(nome, h, margine=MARGINE_F5):
    a, b = h
    print(f"{nome} | {a}-{b} h | 8 h/g: {a/8:.2f}-{b/8:.2f} g, resta {margine-b/8:.2f}..{margine-a/8:.2f} g"
          f" | ritmo fase 2: {a*RITMO:.2f}-{b*RITMO:.2f} g, resta {margine-b*RITMO:.2f}..{margine-a*RITMO:.2f} g")
g, u, k = somma(G), somma(U), somma(K)
print(f"guscio G0-G4: {g[0]}-{g[1]} h; UVM U0,U3-U5: {u[0]}-{u[1]} h; cocotb K1-K2: {k[0]}-{k[1]} h")
vecchio = (g[0] + k[0] + PARTE1[0], g[1] + k[1] + PARTE1[1])
ug = somma(UG3)
nuovo = (g[0] + u[0] + ug[0] + PARTE1[0], g[1] + u[1] + ug[1] + PARTE1[1])
stampa("vecchio: G0-K2 + parte 1 (margine fase 5)", vecchio)
stampa("nuovo: G0-G4 + U0,U3-U5,U5b + parte 1 (margine fase 5)", nuovo)
print(f"nuovo senza parte 1 (UVM da solo con il guscio, STIMA §4: 59-95, piu' U5b): {g[0]+u[0]+ug[0]}-{g[1]+u[1]+ug[1]} h")
# rimedio: U4 (3-5 h) e la parte di U5 oltre il primo banco passano nella 5b; U5 diviso in parti uguali fra 2 o 3 banchi
for nb in (2, 3):
    via = U["U5"][1] * (nb - 1) / nb      # caso alto: U5 a 20 h
    resto = nuovo[1] - U["U4"][1] - via
    print(f"rimedio, caso alto, {nb} banchi: tolte {U['U4'][1] + via:.2f} h; restano {resto:.2f} h = {resto/8:.2f} g, margine {MARGINE_F5-resto/8:.2f} g")
c = (k[0] + K0[0], k[1] + K0[1])
print(f"cocotb dopo la prova finale (K0 + K1-K2): {c[0]}-{c[1]} h | 8 h/g: {c[0]/8:.2f}-{c[1]/8:.2f} g | ritmo fase 2: {c[0]*RITMO:.2f}-{c[1]*RITMO:.2f} g")
# ore del rimedio, intervallo intero: minimo = U4 basso + U5 basso su 2 banchi; massimo = U4 alto + U5 alto su 3 banchi
rmin = U["U4"][0] + U["U5"][0] * 1 / 2
rmax = U["U4"][1] + U["U5"][1] * 2 / 3
print(f"rimedio, ore spostate: U5 {U['U5'][0]/2:.2f}-{U['U5'][1]*2/3:.2f} h; con U4 {rmin:.2f}-{rmax:.2f} h")
