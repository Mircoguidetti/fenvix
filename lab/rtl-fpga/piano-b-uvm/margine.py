# Piano B UVM anticipato (decisione di Mirco del 19/12/2026): ore nuove della fase 5 e della 5b, margine (STIMATO).
# Conta: le ore sul modello C++ che stanno nel margine della fase 5 (prima della prova finale) con le voci nuove
# P0 (controllo slang del guscio), P1 (lato C solo con svdpi.h) e U5c, parte 1 (banco UART di OpenTitan con l'ultimo
# Verilator), sopra le ore gia' nel piano (G0-G4, U0, U3-U5, U5b, parte 1 del "corri da solo":
# lab/rtl-fpga/ordine-uvm/margine.py); il rimedio gia' scritto (U4 e la parte di U5 oltre il primo banco nella 5b);
# le ore della 5b con G5 (segnali interni nel guscio), U5c parte 2 (guscio della UART, dopo G4, G5, N5 e la correzione del
# convertitore) e P2 (xsim, se Mirco dice si'); il costo di P2
# voce B (xsim nell'immagine FPGA di AWS su m7i.4xlarge).
# Giorni in due modi: 8 h = 1 giorno, o il ritmo della fase 2 (66 h per 33,5 giorni del piano).
# Uso: python3 -I margine.py
MARGINE_F5 = 13.5
RITMO = 33.5 / 66
PIANO = {"G0": (6, 10), "G1-G2": (11, 17), "G3": (10, 15), "G4": (6, 10),
         "U0": (6, 10), "U3": (5, 8), "U4": (3, 5), "U5": (12, 20), "U5b": (6, 10), "parte 1": (6, 10)}
NUOVE = {"P0": (1, 2), "P1": (1, 2), "U5c parte 1": (1, 2)}
COCOTB = {"K0": (2, 3), "K1-K2": (9, 15)}
PIANO_B_5B = {"G5": (4, 8), "U5c parte 2": (4, 8), "P2": (4, 8)}
def somma(d):
    return (sum(v[0] for v in d.values()), sum(v[1] for v in d.values()))
def riga(nome, h, margine=MARGINE_F5):
    a, b = h
    print(f"{nome} | {a}-{b} h | 8 h/g: {a/8:.2f}-{b/8:.2f} g, resta {margine-b/8:.2f}..{margine-a/8:.2f} g"
          f" | ritmo fase 2: {a*RITMO:.2f}-{b*RITMO:.2f} g, resta {margine-b*RITMO:.2f}..{margine-a*RITMO:.2f} g")
p, n = somma(PIANO), somma(NUOVE)
tot = (p[0] + n[0], p[1] + n[1])
print(f"ore gia' nel piano (margine fase 5): {p[0]}-{p[1]} h; voci nuove P0+P1+U5c parte 1: {n[0]}-{n[1]} h")
riga("con il Piano B anticipato (margine fase 5)", tot)
for nb in (2, 3):
    via = PIANO["U4"][1] + PIANO["U5"][1] * (nb - 1) / nb
    resto = tot[1] - via
    print(f"rimedio, caso alto, U5 su {nb} banchi: tolte {via:.2f} h; restano {resto:.2f} h = {resto/8:.2f} g, margine {MARGINE_F5-resto/8:.2f} g")
c, b5 = somma(COCOTB), somma(PIANO_B_5B)
c2 = (c[0] + b5[0], c[1] + b5[1])
print(f"fase 5b: cocotb {c[0]}-{c[1]} h; Piano B (G5 + U5c parte 2 + P2) {b5[0]}-{b5[1]} h; insieme {c2[0]}-{c2[1]} h"
      f" | 8 h/g: {c2[0]/8:.2f}-{c2[1]/8:.2f} g | ritmo fase 2: {c2[0]*RITMO:.2f}-{c2[1]*RITMO:.2f} g")
# Costo di P2 voce B, come costi_v4.py: prezzo 0,8064 $/h (Price List API, PIANO-v4 sezione 6, fase 0),
# cambio 1,0855 $/EUR, IVA 22%; tetto = ore x 1,5 piu' 10%.
PREZZO, CAMBIO, IVA = 0.8064, 1.0855, 1.22
for h in PIANO_B_5B["P2"]:
    costo = h * PREZZO / CAMBIO * IVA
    print(f"P2 voce B, {h} h di m7i.4xlarge: {costo:.2f} EUR con IVA, tetto {costo * 1.5 * 1.1:.2f} EUR")
