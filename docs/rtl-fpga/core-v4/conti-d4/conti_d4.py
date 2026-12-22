"""Conti del confronto D4 (../CONFRONTO-D4.md): tre strade per 8 FPGA, a pari compilatore. Tutto in cicli del core.
  A  core di oggi (ISA v2), scambio tutto dopo il calcolo
  B  core di oggi, i valori partono durante il calcolo; la consegna nei registri si fa a motore fermo (contratti/ISA.md §2)
  C  core v4 con V = 1: anche la consegna si fa durante il calcolo, e ogni lotto può arrivare fino alla sua scadenza (ISA-v4.md §5.4)
q = in che punto del calcolo (VCPL) parte l'ultimo valore per le altre FPGA; d = in che punto serve il primo valore ricevuto (scadenza).
Con la v4 nessun ordine e nessun V scende sotto CATENA + L + X: un valore ricevuto serve a calcolarne uno mandato (ISA-v4.md §5.4,
sovrapposizione/RISULTATO.md). q e d non sono misurati. Rifatto in un altro modo, in microsecondi, in conti_d4.awk: `diff <(python3 conti_d4.py) <(awk -f
conti_d4.awk)` è vuoto. Con i valori misurati: `python3 conti_d4.py <clock v4>
<clock B> <VCPL di B> <ultimo invio di B %> <VCPL della v4> <distanza della v4 %>` (nell'awk `-v misure="..."` nello stesso ordine;
`prova_casi.sh` controlla che dicano lo stesso). VCPL della v4 = compilato con le XRCV nel calendario (xrcv.py). Distanza di un lotto = suo ultimo
invio meno sua scadenza, in % del VCPL della v4 (40 se parte al 60 % e serve al 20 % del ciclo dopo; negativa se serve più tardi di quanto parte);
si dà la più alta fra i lotti, che è prudente. "VCPL +5 %" nelle
righe = quanto la v4 si allunga oltre a V4. Ogni ingresso ha la sua fonte."""
import sys

MHZ = 250                       # clock ipotizzato dal piano (non misurato: lo dice la sintesi)
K96, K80 = (4450, 5040), (4980, 5763)   # VCPL MISURATI, fase3a/a2/RISULTATI-A2.md sez. 2, A2 (a), core per FPGA 96 e 80
K_LR10 = K96 + K80              # lr10 con 320 e con 266 core per FPGA: stesso carico per core
TX_64 = (3.56, 7.51)            # µs, STIMATO, stesso file: trasporto FPGA -> memoria host -> FPGA, Rocket 64 core
TX_LR10 = (5.99, 11.25)         # µs, STIMATO, fase3a/risultati/a2-otto/A2-k96-a-a0.txt, lr10 se A2 toglie la stessa parte
TX_LR10_NO = 22.25              # µs, STIMATO, a2-otto/lr10-capo-oggi-byte-k96-a0.txt, caso pesante, lr10 se A2 non toglie niente
SCAMBIO = (380, 787)            # cicli dentro la macchina, MISURATO sull'RTL v4, core-v4/risultati/scambio-a2.txt meno 1 di trasporto
SCAMBIO_OGGI, PASSI_OGGI = 3167, 598    # come SCAMBIO e PASSI con la matrice di oggi (A2 non toglie), MISURATO, scambio_oggi.txt
RACCOLTA_OGGI, VALORI_OGGI = 2227, 2545 # stesso file: passi di raccolta; valori diversi della FPGA 3 se manda gli stessi a tutte
CATENA = 57 * 14                # cicli fra un valore ricevuto e quello mandato che ne dipende: Rocket grande, sovrapposizione/RISULTATO.md,
                                # media dei due archi; nella v4 si aggiunge la XRCV (14)
ARCO = 77 * 14                  # il più lungo dei due: vale per B, che riceve tutto a inizio calcolo
CARICATORE = (692, 1228)        # stesso file: il conto prudente del caricatore, con decisione e agenda dentro
RIGHE = (1.05, 1.61)            # µs di TX_64 che sono dati: 8.960 B / 14,31 + 5.312 B / 12,60; 1,5 x (8.960 / 14,31 + 5.632 / 12,60)
PASSI, LOTTI = 336, 7           # consegna: passi (stesso file) e lotti in arrivo; 4 cicli a lotto oltre ai passi
F_LR10 = 3.32                   # byte di lr10 / byte del 64 core, STIMATO (R5, stesso file di TX_LR10)
PREP = 4                        # cicli fra due Vcycle nella v2 (NPREP di fase3/rtl/fnx_macchina.sv)
V4 = {4450: 4642, 5040: 5225, 4980: 5149, 5763: 5955}      # VCPL di oggi -> VCPL della v4, stesso ordine, con le XRCV nel calendario: MISURATO, xrcv.txt
L, DP, AGENDA = 14, 3, 14       # latenza; registri della decisione; voci dell'agenda (7 lotti in arrivo, 7 in partenza)
OBIETTIVO = 27810               # Hz, 3 x 9,27 kHz su lr10 (PIANO-v4.md §2)
SOGLIA = 0.95                   # regola di CONFRONTO-D4.md §6
EURO_H = 0.8064 / 1.0855 * 1.22 # m7i.4xlarge con IVA (PIANO-v4.md §6, fase 0)


def a(v, tx, s):
    return v + PREP + tx + s


def b(v, tx, s, q, passi=PASSI):        # finisce quando ha consegnato tutto da motore fermo, o quando arriva l'ultimo lotto; poi PREP
    return min(a(v, tx, s), PREP + max(v + passi + 4 * LOTTI, max(q * v, ARCO) + L + tx + s))


def v4(w, x, q, d=0.0, catena=CATENA):  # w = VCPL della v4; x = scambio intero, trasporto e decisione compresi
    return max(w, max((q - d) * w, catena + L) + L + x)


def c(v, x, q, d=0.0, cresce=1.0, catena=CATENA):      # v = VCPL di oggi
    return v4(V4[v] * cresce, x, q, d, catena)


def c2(w, x):                           # V = 2, w = VCPL della v4: q e d non contano più, resta la catena
    return max(w, CATENA + L + L + x)


def x4(tx, s):
    return tx + s + DP + AGENDA


def tronca(x):
    return f'{int(x * 100 + 1e-9) / 100:.2f}'


def campo(valori, n=2):
    return f'{min(valori):.{n}f}-{max(valori):.{n}f}'


def misurato(f4, fb, vb, q, w, distanza):
    """La regola di CONFRONTO-D4.md §6, per un ordine di partenza e un numero di core: ogni strada con il suo programma."""
    if not (50 <= f4 <= 500 and 50 <= fb <= 500 and 1000 <= vb <= 20000 and 1000 <= w <= 20000 and 1 <= q <= 100 and -100 <= distanza <= 100):
        sys.exit('clock in MHz (50-500), VCPL in cicli (1000-20000), ultimo invio (1-100) e distanza (-100-100) in percentuale')
    tx, s = TX_LR10[1], SCAMBIO[1] * F_LR10
    tb = b(vb, tx * fb, s, q / 100, PASSI * F_LR10) / fb
    tc = v4(w, x4(tx * f4, s), distanza / 100) / f4
    t2 = c2(w, x4(tx * f4, s)) / f4
    r = tb / tc
    mb, mc, m2 = (1e6 / x / OBIETTIVO for x in (tb, tc, t2))
    if r < SOGLIA:
        scelta = 'B' if mb >= 1 else 'decide Mirco: R dice B, ma B non arriva all\'obiettivo'
        if mb < 1 <= m2:
            scelta += '; la v4 con due cicli in volo sì (14 giorni in più)'
    elif mc >= 1:
        scelta = 'v4'
    elif m2 < 1:
        scelta = 'decide Mirco: R dice v4, ma non arriva all\'obiettivo' + ('; B sì' if mb >= 1 else '')
    elif mb >= 1:
        scelta = 'decide Mirco: B arriva all\'obiettivo, la v4 solo con due cicli in volo (14 giorni in più)'
    else:
        scelta = 'v4, con due cicli in volo (14 giorni in più)'
    print(f'lr10, pesante: R {int(r * 1000) / 1000:.3f}; margine: B {tronca(mb)}, v4 {tronca(mc)}, v4 con due cicli in volo {tronca(m2)}. Scelta: {scelta}')


if len(sys.argv) > 1:
    if len(sys.argv) != 7:
        sys.exit('servono 6 numeri: clock v4, clock B, VCPL di B, ultimo invio di B, VCPL della v4, distanza della v4')
    misurato(*map(float, sys.argv[1:]))
    sys.exit()

CASI = [(v, i) for v in K96 for i in (0, 1)]
NOME = ('leggero', 'pesante')

print('1. X (cicli) e punto del calcolo entro cui deve partire l\'ultimo valore perché la v4 nasconda tutto, con d = 0')
for i in (0, 1):
    for nome, x in (('misurato', x4(TX_64[i] * MHZ, SCAMBIO[i])), ('del caricatore', TX_64[i] * MHZ + CARICATORE[i])):
        print(f'{NOME[i]}, X {nome}: {x:.0f}; ' + '; '.join(f'VCPL {V4[v]}: {100 * (V4[v] - L - x) / V4[v]:.0f} %' for v in K96))

print('2. Rocket 64 core, 250 MHz: kHz')
for i in (0, 1):
    for v in K96:
        tx, s = TX_64[i] * MHZ, SCAMBIO[i]
        k = [1000 * MHZ / p for p in (a(v, tx, s), b(v, tx, s, 0), c(v, x4(tx, s), 0))]
        print(f'{NOME[i]}, VCPL {v}: A {k[0]:.1f}; B al massimo {k[1]:.1f}; C al massimo {k[2]:.1f}')

r = [(a(v, TX_64[i] * MHZ, SCAMBIO[i]) - RIGHE[i] * MHZ) / c(v, 0, 0) for v, i in CASI]
print(f'C/A al massimo, senza contare due volte le righe ({RIGHE[0] * MHZ:.0f}-{RIGHE[1] * MHZ:.0f} cicli): {campo(r)}')

r = [a(v, TX_64[i] * MHZ, SCAMBIO[i]) / (2 * V4[v]) for v, i in CASI]
print(f'un Vcycle alla volta con V = 2, contro A: tempo {min(1 / y for y in r):.2f}-{max(1 / y for y in r):.2f} volte; una fermata calcolata tardi: '
      f'fino a {max((V4[v] + x4(TX_64[i] * MHZ, SCAMBIO[i])) / V4[v] for v, i in CASI):.1f} volte')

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
        for q in (0.4, 0.6, 0.8, 1.0):
            for n, p in (('B', [b(v, tx, s, q, passi) for v in vv]), ('C', [c(v, x4(tx, s), q) for v in vv]), ('C d 20', [c(v, x4(tx, s), q, 0.2) for v in vv])):
                fuori.append(f'{n} q {100 * q:.0f} {campo([1e6 * MHZ / y / OBIETTIVO for y in p])}')
        print(f'{titolo}, {NOME[i]}: ' + '; '.join(fuori))

print('4b. lr10, 320 core, pesante, se A2 non toglie niente ma VCPL resta quello di A2 (scambio della matrice di oggi)')
tx, s = TX_LR10_NO * MHZ, SCAMBIO_OGGI * F_LR10
ventaglio = (SCAMBIO_OGGI - RACCOLTA_OGGI + -(-VALORI_OGGI // 8)) * F_LR10
for nome, s in (('macchina di oggi', s), ('16 parole per passo invece di 8 (metà dei cicli)', s / 2),
                ('ogni valore raccolto una volta sola', ventaglio), ('tutte e due', ventaglio / 2)):
    passi = PASSI_OGGI * F_LR10 / (1 if s in (SCAMBIO_OGGI * F_LR10, ventaglio) else 2)
    print(f'{nome}: X {x4(tx, s):.0f}; A {campo([1e6 * MHZ / a(v, tx, s) / OBIETTIVO for v in K96])}; '
          + '; '.join(f'B q {100 * q:.0f} {campo([1e6 * MHZ / b(v, tx, s, q, passi) / OBIETTIVO for v in K96])}' for q in (0.2, 0.4, 0.6))
          + ''.join(f'; C d {100 * d:.0f} q {100 * q:.0f} {campo([1e6 * MHZ / c(v, x4(tx, s), q, d) / OBIETTIVO for v in K96])}' for d in (0.0, 0.2) for q in (0.4, 0.6))
          + f'; C al massimo {campo([1e6 * MHZ / c2(V4[v], x4(tx, s)) / OBIETTIVO for v in K96])}')

print('4c. La regola: R = C/B su lr10, 266 e 320 core, pesante, A2 toglie, il più basso fra i quattro VCPL')
tx, s, passi = TX_LR10[1] * MHZ, SCAMBIO[1] * F_LR10, PASSI * F_LR10


def regola(q, d, cresce, x=x4(tx, s), catena=CATENA):
    return min(b(v, tx, s, q, passi) / c(v, x, q, d, cresce, catena) for v in K_LR10)


for cresce in (1.0, 1.05, 1.1):
    print(f'VCPL +{100 * (cresce - 1):.0f} %: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} {regola(q, d, cresce):.2f}' for q in (0.4, 0.6, 0.8, 1.0) for d in (0.0, 0.2, 0.4)))
print('VCPL +0 %, compilato con l\'X prudente del caricatore: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} {regola(q, d, 1.0, tx + CARICATORE[1] * F_LR10):.2f}' for q in (0.4, 0.6, 0.8, 1.0) for d in (0.0, 0.2)))
print(f'C/A al massimo, stesso caso: {campo([a(v, tx, s) / c(v, x4(tx, s), 0) for v in K_LR10])}')
QDG = [(q, d, g) for q in (0.4, 0.6, 0.8, 1.0) for d in (0.0, 0.2, 0.4) for g in (1.0, 1.05, 1.1)]
print(f'con il tratto lungo della catena ({ARCO} cicli) R scende al massimo di {max(regola(*k) - regola(*k, catena=ARCO) for k in QDG):.2f}; con il VCPL misurato e d almeno 20 % il più basso è '
      f'{min(regola(*k, catena=ARCO) for k in QDG if k[1] and k[2] == 1):.2f}; il più basso di tutti a d 0, VCPL +10 %: {min(regola(*k) for k in QDG if not k[1]):.3f}')
print('C con V = 2, stesso caso, margine: ' + campo([1e6 * MHZ / c2(V4[v], x4(tx, s)) / OBIETTIVO for v in K_LR10])
      + '; B se manda tutto entro il 20 % del calcolo: ' + campo([1e6 * MHZ / b(v, tx, s, 0.2, passi) / OBIETTIVO for v in K_LR10]))

print(f'5. Clock della v4, in % di quello del core di oggi (250 MHz), che dà R = {SOGLIA}')
for cresce in (1.0, 1.05, 1.1):
    f = []
    for q in (0.4, 0.6, 0.8, 1.0):
        for d in (0.0, 0.2):
            clock = []
            for v in K_LR10:
                t = b(v, tx, s, q, passi) / MHZ / SOGLIA                             # µs che la v4 può metterci
                k = max((q - d) * V4[v] * cresce, CATENA + L) + L + s + DP + AGENDA
                clock.append(max(V4[v] * cresce / t, k / (t - TX_LR10[1])))
            f.append(f'q {100 * q:.0f} d {100 * d:.0f} {100 * max(clock) / MHZ:.0f} %')
    print(f'VCPL +{100 * (cresce - 1):.0f} %: ' + '; '.join(f))

print('5b. Clock minimo (MHz) per arrivare all\'obiettivo su lr10, 266 e 320 core, pesante, A2 toglie')
t = 1e6 / OBIETTIVO
for q in (0.4, 0.6, 0.8, 1.0):
    fb = [min(max((v + PREP + passi + 4 * LOTTI) / t, (q * v + L + s + PREP) / (t - TX_LR10[1])), (v + PREP + s) / (t - TX_LR10[1])) for v in K_LR10]
    print(f'q {100 * q:.0f}: B {campo(fb, 0)}; ' + '; '.join(
        f'C d {100 * d:.0f} ' + campo([max(V4[v] / t, (max((q - d) * V4[v], CATENA + L) + L + s + DP + AGENDA) / (t - TX_LR10[1])) for v in K_LR10], 0) for d in (0.0, 0.2)))
print('C con V = 2: ' + campo([max(V4[v] / t, (CATENA + L + L + s + DP + AGENDA) / (t - TX_LR10[1])) for v in K_LR10], 0))

print('6. Rapporto C/B se tutti e due i core hanno un altro clock (64 core)')
for f in (125, 200, 250, 300, 375):
    print(f'{f} MHz: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} ' + campo([b(v, TX_64[i] * f, SCAMBIO[i], q) / c(v, x4(TX_64[i] * f, SCAMBIO[i]), q, d) for v, i in CASI])
                                  for q, d in ((0.4, 0.0), (0.6, 0.0), (0.6, 0.2), (0.8, 0.2))))

print('BRAM36 di un core per FPGA grandi, memoria dati nelle URAM (N4-MEMORIA.md: 4 per core), su 2016')
for n in (266, 320):
    print(f'{n} core: oggi con il buffer XSEND nelle BRAM {n * 8}; B, buffer da 512 e tabelle dello scambio {n * 4 + n // 2 + 88}; v4 {n * 5 + 88}')

print('7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi')
LAVORI = (('misura di q, d e VCPL', 0, 1.5, 1.5), ('scambio fra FPGA nella CL (PCIM)', 5, 5, 5), ('scambio veloce nel core di oggi', 5, 5, 0),
          ('attacco del core alla shell', 0, 0, 2), ('compilatore per 8 FPGA', 3, 6, 10), ('programma host', 11.5, 11.5, 14.5), ('comandi AWS', 0.5, 0.5, 1),
          ('programma e memoria nelle URAM, per lr10', 1, 1, 1))
for nome, *g in LAVORI:
    print(f'{nome}: A {g[0]:g}, B {g[1]:g}, C {g[2]:g}')
print('totale: ' + ', '.join(f'{n} {sum(x[j + 1] for x in LAVORI):g}' for j, n in enumerate('ABC')))
for h in (6, 11, 16):
    e = EURO_H * h
    print(f'una sintesi da {h} h: {e:.2f} euro; 30: {30 * e:.0f} euro; 20 della fase 4: {20 * e:.0f} euro')
