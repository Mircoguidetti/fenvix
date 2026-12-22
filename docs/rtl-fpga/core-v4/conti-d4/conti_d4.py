"""Conti del confronto D4 (../CONFRONTO-D4.md): tre strade per 8 FPGA, a pari compilatore. Tutto in cicli del core.
  A  core di oggi (ISA v2), scambio tutto dopo il calcolo
  B  core di oggi, i valori partono durante il calcolo; la consegna nei registri si fa a motore fermo (contratti/ISA.md §2)
  C  core v4 con V = 1: anche la consegna si fa durante il calcolo, e ogni lotto può arrivare fino alla sua scadenza (ISA-v4.md §5.4)
q = in che punto del calcolo (VCPL) parte l'ultimo valore per le altre FPGA; d = in che punto serve il primo valore ricevuto (scadenza).
q e d non sono misurati. Rifatto in un altro modo, in microsecondi, in conti_d4.awk: `diff <(python3 conti_d4.py) <(awk -f
conti_d4.awk)` è vuoto. Ogni ingresso ha la sua fonte; nessuna misura nuova."""

MHZ = 250                       # clock ipotizzato dal piano (non misurato: lo dice la sintesi)
K96, K80 = (4450, 5040), (4980, 5763)   # VCPL MISURATI, fase3a/a2/RISULTATI-A2.md sez. 2, A2 (a), core per FPGA 96 e 80
TX_64 = (3.56, 7.51)            # µs, STIMATO, stesso file: trasporto FPGA -> memoria host -> FPGA, Rocket 64 core
TX_LR10 = (5.99, 11.25)         # µs, STIMATO, fase3a/risultati/a2-otto/A2-k96-a-a0.txt, lr10 se A2 toglie la stessa parte
TX_LR10_NO = (13.19, 22.25)     # µs, STIMATO, a2-otto/lr10-capo-oggi-byte-k96-a0.txt, lr10 se A2 non toglie niente
SCAMBIO = (380, 787)            # cicli dentro la macchina, MISURATO sull'RTL v4, core-v4/risultati/scambio-a2.txt meno 1 di trasporto
CARICATORE = (692, 1228)        # stesso file: il conto prudente del caricatore, con decisione e agenda dentro
RIGHE = (1.05, 1.61)            # µs di TX_64 che sono dati: 8.960 B / 14,31 + 5.312 B / 12,60; 1,5 x (8.960 / 14,31 + 5.632 / 12,60)
PASSI, LOTTI = 336, 7           # consegna: passi (stesso file) e lotti in arrivo; 4 cicli a lotto oltre ai passi
F_LR10 = 3.32                   # byte di lr10 / byte del 64 core, STIMATO (R5, stesso file di TX_LR10)
PREP = 4                        # cicli fra due Vcycle nella v2 (NPREP di fase3/rtl/fnx_macchina.sv)
XRCV = 28                       # istruzioni in più per core nella v4, almeno (ISA-v4.md §9)
L, DP, AGENDA = 14, 3, 14       # latenza; registri della decisione; voci dell'agenda (7 lotti in arrivo, 7 in partenza)
OBIETTIVO = 27810               # Hz, 3 x 9,27 kHz su lr10 (PIANO-v4.md §2)
EURO_H = 0.8064 / 1.0855 * 1.22 # m7i.4xlarge con IVA (PIANO-v4.md §7)


def a(v, tx, s):
    return v + PREP + tx + s


def b(v, tx, s, q, passi=PASSI):        # finisce quando ha consegnato tutto da motore fermo, o quando arriva l'ultimo lotto
    return min(a(v, tx, s), max(v + PREP + passi + 4 * LOTTI, q * v + L + tx + s))


def c(v, x, q, d=0.0, cresce=1.0):      # x = scambio intero, trasporto e decisione compresi
    return max(v * cresce + XRCV, (q - d) * v * cresce + L + x)


def x4(tx, s):
    return tx + s + DP + AGENDA


def campo(valori, n=2):
    return f'{min(valori):.{n}f}-{max(valori):.{n}f}'


CASI = [(v, i) for v in K96 for i in (0, 1)]
NOME = ('leggero', 'pesante')

print('1. X (cicli) e punto del calcolo entro cui deve partire l\'ultimo valore perché la v4 nasconda tutto, con d = 0')
for i in (0, 1):
    for nome, x in (('misurato', x4(TX_64[i] * MHZ, SCAMBIO[i])), ('del caricatore', TX_64[i] * MHZ + CARICATORE[i])):
        print(f'{NOME[i]}, X {nome}: {x:.0f}; ' + '; '.join(f'VCPL {v}: {100 * (v - L - x) / v:.0f} %' for v in K96))

print('2. Rocket 64 core, 250 MHz: kHz')
for i in (0, 1):
    for v in K96:
        tx, s = TX_64[i] * MHZ, SCAMBIO[i]
        k = [1000 * MHZ / p for p in (a(v, tx, s), b(v, tx, s, 0), c(v, x4(tx, s), 0))]
        print(f'{NOME[i]}, VCPL {v}: A {k[0]:.1f}; B al massimo {k[1]:.1f}; C al massimo {k[2]:.1f}')

r = [(a(v, TX_64[i] * MHZ, SCAMBIO[i]) - RIGHE[i] * MHZ) / c(v, 0, 0) for v, i in CASI]
print(f'C/A al massimo, senza contare due volte le righe ({RIGHE[0] * MHZ:.0f}-{RIGHE[1] * MHZ:.0f} cicli): {campo(r)}')

print('3. Rocket 64 core, 250 MHz: rapporti di velocità')
for q in (0.4, 0.6, 0.8, 1.0):
    r = {n: [] for n in ('B/A', 'C/A', 'C/B', 'C/B d 20', 'C/B d 40', 'C/B X caricatore', 'C/B VCPL +10', 'C/B d 20 VCPL +10')}
    for v, i in CASI:
        tx, s = TX_64[i] * MHZ, SCAMBIO[i]
        pa, pb, x = a(v, tx, s), b(v, tx, s, q), x4(tx, s)
        r['B/A'].append(pa / pb)
        r['C/A'].append(pa / c(v, x, q))
        r['C/B'].append(pb / c(v, x, q))
        r['C/B d 20'].append(pb / c(v, x, q, 0.2))
        r['C/B d 40'].append(pb / c(v, x, q, 0.4))
        r['C/B X caricatore'].append(pb / c(v, tx + CARICATORE[i], q))
        r['C/B VCPL +10'].append(pb / c(v, x, q, 0.0, 1.1))
        r['C/B d 20 VCPL +10'].append(pb / c(v, x, q, 0.2, 1.1))
    print(f'q {100 * q:.0f} %: ' + '; '.join(f'{n} {campo(x)}' for n, x in r.items()))

print('4. lr10, margine sull\'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz')
for titolo, vv, t in (('A2 toglie, 320 core', K96, TX_LR10), ('A2 toglie, 266 core', K80, TX_LR10), ('A2 non toglie, 320 core', K96, TX_LR10_NO)):
    for i in (0, 1):
        tx, s, passi = t[i] * MHZ, SCAMBIO[i] * F_LR10, PASSI * F_LR10
        fuori = [f'A {campo([1e6 * MHZ / a(v, tx, s) / OBIETTIVO for v in vv])}']
        for q in (0.4, 0.6, 0.8):
            for n, p in (('B', [b(v, tx, s, q, passi) for v in vv]), ('C', [c(v, x4(tx, s), q) for v in vv]), ('C d 20', [c(v, x4(tx, s), q, 0.2) for v in vv])):
                fuori.append(f'{n} q {100 * q:.0f} {campo([1e6 * MHZ / y / OBIETTIVO for y in p])}')
        print(f'{titolo}, {NOME[i]}: ' + '; '.join(fuori))

print('5. Clock della v4 (MHz) sotto cui la strada B a 250 MHz va di più (64 core)')
for q in (0.4, 0.6, 0.8, 1.0):
    for d in (0.0, 0.2):
        f = []
        for v, i in CASI:
            t = b(v, TX_64[i] * MHZ, SCAMBIO[i], q) / MHZ                       # µs della strada B
            k = (q - d) * v + L + SCAMBIO[i] + DP + AGENDA                      # cicli della v4 che non sono trasporto
            f.append(max((v + XRCV) / t, k / (t - TX_64[i])))
        print(f'q {100 * q:.0f} %, d {100 * d:.0f} %: {campo(f, 0)}')

print('6. Rapporto C/B se tutti e due i core hanno un altro clock (64 core)')
for f in (125, 200, 250, 300, 375):
    print(f'{f} MHz: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} ' + campo([b(v, TX_64[i] * f, SCAMBIO[i], q) / c(v, x4(TX_64[i] * f, SCAMBIO[i]), q, d) for v, i in CASI])
                                  for q, d in ((0.4, 0.0), (0.6, 0.0), (0.6, 0.2), (0.8, 0.2))))

print('7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi')
LAVORI = (('misura di q, d e VCPL', 0, 1.5, 1.5), ('scambio fra FPGA nella CL (PCIM)', 5, 5, 5), ('scambio veloce nel core di oggi', 5, 5, 0),
          ('attacco del core alla shell', 0, 0, 2), ('compilatore per 8 FPGA', 3, 6, 10), ('programma host', 11.5, 11.5, 14.5), ('comandi AWS', 0.5, 0.5, 1))
for nome, *g in LAVORI:
    print(f'{nome}: A {g[0]:g}, B {g[1]:g}, C {g[2]:g}')
print('totale: ' + ', '.join(f'{n} {sum(x[j + 1] for x in LAVORI):g}' for j, n in enumerate('ABC')))
for h in (6, 11, 16):
    e = EURO_H * h
    print(f'una sintesi da {h} h: {e:.2f} euro; 30: {30 * e:.0f} euro; 20 della fase 4: {20 * e:.0f} euro')
