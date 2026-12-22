"""Conti del confronto D4 (../CONFRONTO-D4.md): core di oggi (ISA v2) contro core v4 (V = 1), con lo scambio intero.
Tutto in cicli del core. Rifatto in modo indipendente, in microsecondi, in conti_d4.awk: `diff <(python3 conti_d4.py)
<(awk -f conti_d4.awk)` è vuoto. Ogni ingresso ha la sua fonte; nessuna misura nuova."""

MHZ = 250                       # clock ipotizzato dal piano (non misurato: lo dice la sintesi)
VCPL = (4450, 5040)             # MISURATO, fase3a/a2/RISULTATI-A2.md sez. 2, A2 (a) a k 96
TX_64 = (3.56, 7.51)            # µs, STIMATO, stesso file: trasporto FPGA -> memoria host -> FPGA, Rocket 64 core
TX_LR10 = (5.99, 11.25)         # µs, STIMATO, fase3a/risultati/a2-otto/A2-k96-a-a0.txt, lr10 se A2 toglie la stessa parte
RIGHE = (1.05, 1.61)            # µs di TX_64 che sono dati: (8.960 B / 14,31 + 5.312 B / 12,60) e 1,5 x (... 5.632 B ...)
SCAMBIO = (380, 787)            # cicli dentro la macchina, MISURATO sull'RTL v4, core-v4/risultati/scambio-a2.txt meno 1 di trasporto
F_LR10 = 3.32                   # byte di lr10 / byte del 64 core, STIMATO (R5, stesso file di TX_LR10)
PREP = 4                        # cicli fra due Vcycle nella v2 (NPREP di fase3/rtl/fnx_macchina.sv)
XRCV = 28                       # istruzioni in più per core nella v4, almeno (ISA-v4.md §9)
L, DP, AGENDA = 14, 3, 14       # latenza; registri della decisione; voci dell'agenda (7 lotti in arrivo, 7 in partenza)
OBIETTIVO = 27810               # Hz, 3 x 9,27 kHz su lr10 (PIANO-v4.md §2)
EURO_H = 0.8064 / 1.0855 * 1.22 # m7i.4xlarge con IVA (PIANO-v4.md §7)


def v2(vcpl, tx, s):            # calcolo, poi scambio
    return vcpl + PREP + tx + s


def v4(vcpl, tx, s, quota):     # quota: parte del periodo in cui finiscono le operazioni che servono alle altre FPGA
    x = tx + s + DP + AGENDA
    return max(vcpl + XRCV, quota * vcpl + L + x)


def v4_nascosto(vcpl):
    return vcpl + XRCV


print('1. X e quota: il lotto più lento deve partire entro (VCPL - L - X) / VCPL')
for v in VCPL:
    for i in (0, 1):
        x = TX_64[i] * MHZ + SCAMBIO[i] + DP + AGENDA
        print(f'VCPL {v} caso {"leggero" if i == 0 else "pesante"}: X {x:.0f} cicli, quota {100 * (v - L - x) / v:.0f} %')

print('2. Rocket 64 core, 250 MHz: kHz del core di oggi, della v4 con lo scambio tutto nascosto, rapporto')
for v in VCPL:
    for i in (0, 1):
        a, b = v2(v, TX_64[i] * MHZ, SCAMBIO[i]), v4_nascosto(v)
        c = v2(v, (TX_64[i] - RIGHE[i]) * MHZ, SCAMBIO[i])
        print(f'VCPL {v} caso {"leggero" if i == 0 else "pesante"}: {1000 * MHZ / a:.1f} {1000 * MHZ / b:.1f} rapporto {a / b:.2f}; '
              f'senza contare due volte le righe {c / b:.2f}; la v4 pareggia con un clock di {MHZ * b / a:.0f} MHz')

r = [2 * v4_nascosto(v) / v2(v, TX_64[i] * MHZ, SCAMBIO[i]) for v in VCPL for i in (0, 1)]
print(f'corse da un Vcycle con V = 2: da {min(r):.2f} a {max(r):.2f} volte il tempo della v2')

print('3. Quanto resta del guadagno se le operazioni per le altre FPGA finiscono più tardi (64 core, 250 MHz)')
for q in (0.4, 0.6, 0.8, 1.0):
    r = [v2(v, TX_64[i] * MHZ, SCAMBIO[i]) / v4(v, TX_64[i] * MHZ, SCAMBIO[i], q) for v in VCPL for i in (0, 1)]
    print(f'quota {100 * q:.0f} %: da {min(r):.2f} a {max(r):.2f}')

print('4. Clock diversi (64 core, tutto nascosto, tutti e due i core allo stesso clock)')
for f in (125, 200, 250, 300, 375):
    r = [v2(v, TX_64[i] * f, SCAMBIO[i]) / v4_nascosto(v) for v in VCPL for i in (0, 1)]
    print(f'{f} MHz: da {min(r):.2f} a {max(r):.2f}')

print('5. lr10, margine sull\'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz')
for v in VCPL:
    for i in (0, 1):
        tx, s = TX_LR10[i] * MHZ, SCAMBIO[i] * F_LR10
        m = [1e6 * MHZ / p / OBIETTIVO for p in (v2(v, tx, s), v4(v, tx, s, 0.4), v4(v, tx, s, 0.6), v4(v, tx, s, 0.8), v4_nascosto(v))]
        print(f'VCPL {v} caso {"leggero" if i == 0 else "pesante"}: X {tx + s + DP + AGENDA:.0f}; oggi {m[0]:.2f}; '
              f'v4 con quota 40 % {m[1]:.2f}, 60 % {m[2]:.2f}, 80 % {m[3]:.2f}; tutto nascosto {m[4]:.2f}')

print('6. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi')
LAVORI = (('scambio fra FPGA nella CL (PCIM)', 5, 5), ('scambio veloce nel core di oggi', 5, 0), ('attacco del core alla shell', 0, 2),
          ('tabelle dei lotti nel compilatore', 1, 0), ('compilatore v4', 0, 10), ('programma host', 11.5, 14.5), ('comandi AWS', 0.5, 1))
for nome, a, b in LAVORI:
    print(f'{nome}: oggi {a:g}, v4 {b:g}')
print(f'totale: oggi {sum(x[1] for x in LAVORI):g}, v4 {sum(x[2] for x in LAVORI):g}')
for h in (6, 11, 16):
    e = EURO_H * h
    print(f'una sintesi da {h} h: {e:.2f} euro; 30: {30 * e:.0f} euro; 20 della fase 4: {20 * e:.0f} euro')
