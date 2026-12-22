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
TX_LR10_NO = 22.25              # µs, STIMATO, a2-otto/lr10-capo-oggi-byte-k96-a0.txt, caso pesante, lr10 se A2 non toglie niente
SCAMBIO = (380, 787)            # cicli dentro la macchina, MISURATO sull'RTL v4, core-v4/risultati/scambio-a2.txt meno 1 di trasporto
SCAMBIO_OGGI, PASSI_OGGI = 3167, 598    # come SCAMBIO e PASSI con la matrice di oggi (A2 non toglie), MISURATO, scambio_oggi.txt
PAROLE_OGGI = 59054             # parole che manda la FPGA 3 in quel caso con lr10, stesso file; la raccolta ne prende 8 per passo
CARICATORE = (692, 1228)        # stesso file: il conto prudente del caricatore, con decisione e agenda dentro
RIGHE = (1.05, 1.61)            # µs di TX_64 che sono dati: 8.960 B / 14,31 + 5.312 B / 12,60; 1,5 x (8.960 / 14,31 + 5.632 / 12,60)
PASSI, LOTTI = 336, 7           # consegna: passi (stesso file) e lotti in arrivo; 4 cicli a lotto oltre ai passi
F_LR10 = 3.32                   # byte di lr10 / byte del 64 core, STIMATO (R5, stesso file di TX_LR10)
PREP = 4                        # cicli fra due Vcycle nella v2 (NPREP di fase3/rtl/fnx_macchina.sv)
XRCV = 28                       # istruzioni in più per core nella v4, almeno (ISA-v4.md §9)
L, DP, AGENDA = 14, 3, 14       # latenza; registri della decisione; voci dell'agenda (7 lotti in arrivo, 7 in partenza)
OBIETTIVO = 27810               # Hz, 3 x 9,27 kHz su lr10 (PIANO-v4.md §2)
SOGLIA = 0.95                   # regola di CONFRONTO-D4.md §6
EURO_H = 0.8064 / 1.0855 * 1.22 # m7i.4xlarge con IVA (PIANO-v4.md §7)


def a(v, tx, s):
    return v + PREP + tx + s


def b(v, tx, s, q, passi=PASSI):        # finisce quando ha consegnato tutto da motore fermo, o quando arriva l'ultimo lotto; poi PREP
    return min(a(v, tx, s), max(v + 2 * PREP + passi + 4 * LOTTI, q * v + L + tx + s + PREP))


def c(v, x, q, d=0.0, cresce=1.0, V=1):         # x = scambio intero, trasporto e decisione compresi; V = Vcycle in volo
    return max(v * cresce + XRCV, ((q - d) * v * cresce + L + x) / V)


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

r = [a(v, TX_64[i] * MHZ, SCAMBIO[i]) / (2 * (v + XRCV)) for v, i in CASI]
print(f'un Vcycle alla volta con V = 2, contro A: tempo {min(1 / y for y in r):.2f}-{max(1 / y for y in r):.2f} volte; una fermata calcolata tardi: '
      f'fino a {max((v + x4(TX_64[i] * MHZ, SCAMBIO[i])) / v for v, i in CASI):.1f} volte')

print('3. Rocket 64 core, 250 MHz: rapporti di velocità')
for q in (0.4, 0.6, 0.8, 1.0):
    r = {n: [] for n in ('B/A', 'C/A', 'C/B', 'C/B d 20', 'C/B d 40', 'C/B X caricatore', 'C/B VCPL +10', 'C/B d 20 VCPL +10', 'C/B X caricatore VCPL +10')}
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
        r['C/B X caricatore VCPL +10'].append(pb / c(v, tx + CARICATORE[i], q, 0.0, 1.1))
    print(f'q {100 * q:.0f} %: ' + '; '.join(f'{n} {campo(x)}' for n, x in r.items()))

print('4. lr10, margine sull\'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz')
for titolo, vv, t in (('A2 toglie, 320 core', K96, TX_LR10), ('A2 toglie, 266 core', K80, TX_LR10)):
    for i in (0, 1):
        tx, s, passi = t[i] * MHZ, SCAMBIO[i] * F_LR10, PASSI * F_LR10
        fuori = [f'A {campo([1e6 * MHZ / a(v, tx, s) / OBIETTIVO for v in vv])}']
        for q in (0.4, 0.6, 0.8):
            for n, p in (('B', [b(v, tx, s, q, passi) for v in vv]), ('C', [c(v, x4(tx, s), q) for v in vv]), ('C d 20', [c(v, x4(tx, s), q, 0.2) for v in vv])):
                fuori.append(f'{n} q {100 * q:.0f} {campo([1e6 * MHZ / y / OBIETTIVO for y in p])}')
        print(f'{titolo}, {NOME[i]}: ' + '; '.join(fuori))

print('4b. lr10, 320 core, pesante, se A2 non toglie niente (scambio della matrice di oggi)')
tx, s, passi = TX_LR10_NO * MHZ, SCAMBIO_OGGI * F_LR10, PASSI_OGGI * F_LR10
for nome, s in (('raccolta e consegna di oggi, 8 parole per passo', s), ('raddoppiate, 16 parole per passo (metà dei cicli)', s / 2)):
    fuori = [f'A {campo([1e6 * MHZ / a(v, tx, s) / OBIETTIVO for v in K96])}']
    for q in (0.4, 0.6, 0.8):
        fuori.append(f'B q {100 * q:.0f} {campo([1e6 * MHZ / b(v, tx, s, q, passi) / OBIETTIVO for v in K96])}')
        for V in (1, 2):
            fuori.append(f'C V {V} q {100 * q:.0f} {campo([1e6 * MHZ / c(v, x4(tx, s), q, V=V) / OBIETTIVO for v in K96])}')
    print(f'{nome}: ' + '; '.join(fuori))
print(f'tetto di ogni strada con 8 parole per passo: {1e6 * MHZ / (PAROLE_OGGI / 8) / OBIETTIVO:.2f}; con 16: {1e6 * MHZ / (PAROLE_OGGI / 16) / OBIETTIVO:.2f}')

print('4c. La regola: R = C/B su lr10, 320 core, pesante, A2 toglie, il più basso fra i due VCPL')
tx, s, passi = TX_LR10[1] * MHZ, SCAMBIO[1] * F_LR10, PASSI * F_LR10


def regola(q, d, cresce, x=x4(tx, s)):
    return min(b(v, tx, s, q, passi) / c(v, x, q, d, cresce) for v in K96)


for cresce in (1.0, 1.05, 1.1):
    print(f'VCPL +{100 * (cresce - 1):.0f} %: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} {regola(q, d, cresce):.2f}' for q in (0.4, 0.6, 0.8, 1.0) for d in (0.0, 0.2, 0.4)))
print('VCPL +0 %, compilato con l\'X prudente del caricatore: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} {regola(q, d, 1.0, tx + CARICATORE[1] * F_LR10):.2f}' for q in (0.4, 0.6, 0.8, 1.0) for d in (0.0, 0.2)))
print('C con V = 2, stesso caso, margine: ' + '; '.join(f'q {100 * q:.0f} {campo([1e6 * MHZ / c(v, x4(tx, s), q, V=2) / OBIETTIVO for v in K96])}' for q in (0.4, 0.6, 0.8, 1.0)))

print(f'5. Clock della v4, in % di quello del core di oggi, che dà R = {SOGLIA} (VCPL uguale)')
for fb in (200, 250):
    f = []
    for q in (0.4, 0.6, 0.8, 1.0):
        for d in (0.0, 0.2):
            clock = []
            for v in K96:
                t = b(v, TX_LR10[1] * fb, s, q, passi) / fb / SOGLIA                 # µs che la v4 può metterci
                clock.append(max((v + XRCV) / t, ((q - d) * v + L + s + DP + AGENDA) / (t - TX_LR10[1])))
            f.append(f'q {100 * q:.0f} d {100 * d:.0f} {100 * max(clock) / fb:.0f} %')
    print(f'core di oggi a {fb} MHz: ' + '; '.join(f))

print('5b. Clock minimo (MHz) per arrivare all\'obiettivo su lr10, 320 core, pesante, A2 toglie')
t = 1e6 / OBIETTIVO
for q in (0.4, 0.6, 0.8):
    fb = [max((v + 2 * PREP + passi + 4 * LOTTI) / t, (q * v + L + s + PREP) / (t - TX_LR10[1])) for v in K96]
    f1 = [max((v + XRCV) / t, (q * v + L + s + DP + AGENDA) / (t - TX_LR10[1])) for v in K96]
    f2 = [max((v + XRCV) / t, (q * v + L + s + DP + AGENDA) / (2 * t - TX_LR10[1])) for v in K96]
    print(f'q {100 * q:.0f}: B {campo(fb, 0)}; C {campo(f1, 0)}; C con V = 2 {campo(f2, 0)}')

print('6. Rapporto C/B se tutti e due i core hanno un altro clock (64 core)')
for f in (125, 200, 250, 300, 375):
    print(f'{f} MHz: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} ' + campo([b(v, TX_64[i] * f, SCAMBIO[i], q) / c(v, x4(TX_64[i] * f, SCAMBIO[i]), q, d) for v, i in CASI])
                                  for q, d in ((0.4, 0.0), (0.6, 0.0), (0.6, 0.2), (0.8, 0.2))))

print('BRAM36 di un core per FPGA grandi, memoria dati nelle URAM (N4-MEMORIA.md: 4 per core), su 2016')
for n in (266, 320):
    print(f'{n} core: oggi con il buffer XSEND nelle BRAM {n * 8}; oggi con il buffer da 512 {n * 4 + n // 2}; v4 {n * 5 + 88}')

print('7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi')
LAVORI = (('misura di q, d e VCPL', 0, 1.5, 1.5), ('scambio fra FPGA nella CL (PCIM)', 5, 5, 5), ('scambio veloce nel core di oggi', 5, 5, 0),
          ('attacco del core alla shell', 0, 0, 2), ('compilatore per 8 FPGA', 3, 6, 10), ('programma host', 11.5, 11.5, 14.5), ('comandi AWS', 0.5, 0.5, 1))
for nome, *g in LAVORI:
    print(f'{nome}: A {g[0]:g}, B {g[1]:g}, C {g[2]:g}')
print('totale: ' + ', '.join(f'{n} {sum(x[j + 1] for x in LAVORI):g}' for j, n in enumerate('ABC')))
for h in (6, 11, 16):
    e = EURO_H * h
    print(f'una sintesi da {h} h: {e:.2f} euro; 30: {30 * e:.0f} euro; 20 della fase 4: {20 * e:.0f} euro')
