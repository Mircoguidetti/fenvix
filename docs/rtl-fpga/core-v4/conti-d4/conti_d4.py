"""Conti del confronto D4 (../CONFRONTO-D4-stime.md): tre strade per 8 FPGA, a pari compilatore. Tutto in cicli del core.
  A  core di oggi (ISA v2), scambio tutto dopo il calcolo
  B  core di oggi, i valori partono durante il calcolo; la consegna nei registri si fa a motore fermo (contratti/ISA.md §2)
  C  core v4 con V = 1: anche la consegna si fa durante il calcolo, e ogni lotto può arrivare fino alla sua scadenza (ISA-v4.md §5.4)
q = in che punto del calcolo (VCPL) parte l'ultimo valore per le altre FPGA; d = in che punto serve il primo valore ricevuto (scadenza).
Con la v4 nessun ordine e nessun V scende sotto CATENA + L + X: un valore ricevuto serve a calcolarne uno mandato (ISA-v4.md §5.4,
sovrapposizione/RISULTATO.md). q e d non sono misurati.
VCPL e scambio dentro la macchina di ogni strada sono MISURATI, programma per programma, in dati.txt (xrcv.py e scambio_vero.py): i valori
ricevuti sono divisi fra i core nello stesso modo per tutte le strade. Lo scambio dipende da q: più i valori partono presto, più fanno fila. "+5 %" e "+10 %" = quanto la v4 si allunga oltre a quello.
Rifatto in un altro modo, in microsecondi, in conti_d4.awk; `prova_casi.sh` controlla che dicano lo stesso.
Con altri valori misurati (nell'awk `-v misure="..."` nello stesso ordine):
  python3 conti_d4.py <clock v4> <clock B> <B: VCPL> <ultimo invio %> <scambio> <passi di consegna> <v4: VCPL> <distanza %> <scambio> [<crescita B> <crescita v4> [<trasporto µs>]]
Lo scambio è quello del 64 core: il comando aggiunge i cicli di lr10, cioè S_LR10 o le due crescite misurate, se ci sono. Con il trasporto in fondo i
numeri sono già quelli di lr10 vero: crescite 0 e 0, e i passi di consegna restano come sono. Il trasporto è il secondo TX_NS di fase3a/conto/otto.py --matrice, / 1000.
Distanza di un lotto = suo ultimo invio meno sua scadenza, in % del VCPL della v4 (40 se parte al 60 % e serve al 20 % del ciclo dopo;
negativa se serve più tardi di quanto parte; con due cicli in volo può passare 100); si dà la più alta fra i lotti, che è prudente. Ogni ingresso ha la sua fonte."""
import os
import re
import sys

MHZ = 250                       # clock ipotizzato dal piano (non misurato: lo dice la sintesi)
TX_64 = (3.56, 7.51)            # µs, STIMATO, fase3a/a2/RISULTATI-A2.md sez. 2: trasporto FPGA -> memoria host -> FPGA, Rocket 64 core
TX_LR10 = (5.99, 11.25)         # µs, STIMATO, fase3a/risultati/a2-otto/A2-k96-a-a0.txt, lr10 se A2 toglie la stessa parte
TX_LR10_NO = 22.25              # µs, STIMATO, a2-otto/lr10-capo-oggi-byte-k96-a0.txt, caso pesante, lr10 se A2 non toglie niente
SCAMBIO_OGGI, PASSI_OGGI = 3167, 598    # scambio e passi con la matrice di oggi (A2 non toglie), MISURATO con i core di arrivo a caso, scambio_oggi.txt
RACCOLTA_OGGI, VALORI_OGGI = 2227, 2545 # stesso file: passi di raccolta; valori diversi della FPGA 3 se manda gli stessi a tutte
CATENA = 57 * 14                # cicli fra un valore ricevuto e quello mandato che ne dipende: Rocket grande, sovrapposizione/RISULTATO.md,
                                # media dei due archi; nella v4 si aggiunge la XRCV (14)
ARCO = 77 * 14                  # il più lungo dei due: vale per B, che riceve tutto a inizio calcolo
RIGHE = (1.05, 1.61)            # µs di TX_64 che sono dati: 8.960 B / 14,31 + 5.312 B / 12,60; 1,5 x (8.960 / 14,31 + 5.632 / 12,60)
LOTTI = 7                       # lotti in arrivo; 4 cicli a lotto oltre ai passi della consegna
F_LR10 = 3.32                   # byte di lr10 / byte del 64 core, STIMATO (R5, stesso file di TX_LR10)
PASSI_LR10 = 2.85               # passi di consegna di lr10 / del 64 core: media dei 30 casi di B a 3,32 copie, da 2,77 a 2,95 (scambio_vero.txt)
S_LR10 = 1699                   # cicli di scambio che lr10 ha in più del 64 core: il più alto fra 60 casi, conto del caricatore con 3 e 4 copie, a
                                # 3,32 (scambio_vero.txt). La raccolta non cresce come i valori: i passi portano più parole
PREP = 4                        # cicli fra due Vcycle nella v2 (NPREP di fase3/rtl/fnx_macchina.sv)
L, DP, AGENDA = 14, 3, 14       # latenza; registri della decisione; voci dell'agenda (7 lotti in arrivo, 7 in partenza)
OBIETTIVO = 27810               # Hz, 3 x 9,27 kHz su lr10 (PIANO-v4.md §2)
SOGLIA = 0.95                   # regola di CONFRONTO-D4-stime.md §6
EURO_H = 0.8064 / 1.0855 * 1.22 # m7i.4xlarge con IVA (PIANO-v4.md §6, fase 0)
Q = (0.4, 0.6, 0.8, 1.0)
TUTTI = (0.2,) + Q               # i q a cui lo scambio è misurato


class Programma:
    """uno stesso ordine compilato per B (e A) e per la v4. sb, s4, k4: scambio per ogni q di TUTTI."""

    def __init__(self, numeri, lr10=False):
        self.vb, self.pb, *sb = numeri[:7]
        self.v4, *s4 = numeri[7:13]
        g = S_LR10 if lr10 else 0
        self.pb *= PASSI_LR10 if lr10 else 1
        self.sb, self.s4, self.k4 = ({q: x + g for q, x in zip(TUTTI, y)} for y in (sb, s4, numeri[13:]))


def a(p, tx):                           # parte tutto a calcolo finito, ma la raccolta ha già seguito gli invii
    return p.vb + PREP + tx + p.sb[1.0]


def b(p, tx, q, s=None):                # finisce quando ha consegnato tutto da motore fermo, o quando arriva l'ultimo lotto; poi PREP
    return min(a(p, tx), PREP + max(p.vb + p.pb + 4 * LOTTI, max(q * p.vb, ARCO) + L + tx + (p.sb[q] if s is None else s)))


def c(p, tx, q, d=0.0, cresce=1.0, catena=CATENA, s=None):      # s = scambio, se non quello misurato a quel q
    w = p.v4 * cresce
    return max(w, max((q - d) * w, catena + L) + L + tx + (p.s4[q] + DP + AGENDA if s is None else s))


def c2(p, tx):                          # V = 2: q e d non contano più, resta la catena
    return max(p.v4, CATENA + L + L + tx + p.s4[1.0] + DP + AGENDA)


def meglio(strada, p, tx, *altro):      # il q migliore
    return min(strada(p, tx, q, *altro) for q in TUTTI)


def tronca(x):
    return f'{int(x * 1000) / 1000:.3f}'


def campo(valori, n=2):
    return f'{min(valori):.{n}f}-{max(valori):.{n}f}'


def misurato(f4, fb, vb, q, sb, pb, v4, distanza, s4, piu_b=S_LR10, piu_4=S_LR10, tx=0):
    """La regola di CONFRONTO-D4-stime.md §6, per un ordine di partenza e un numero di core: ogni strada con il suo programma."""
    if not (50 <= f4 <= 500 and 50 <= fb <= 500 and 1000 <= vb <= 20000 and 1000 <= v4 <= 20000 and 1 <= q <= 100 and -100 <= distanza <= 200
            and 100 <= sb <= 20000 and 100 <= s4 <= 20000 and 100 <= pb <= 10000
            and 0 <= piu_b <= 5000 and 0 <= piu_4 <= 5000 and (not tx or 1 <= tx <= 100 and not piu_b and not piu_4)):
        sys.exit('clock in MHz (50-500), VCPL in cicli (1000-20000), ultimo invio (1-100) e distanza (-100-200) in %, '
                 'scambio (100-20000), passi (100-10000), crescite (0-5000), trasporto in µs (1-100, solo con crescite 0 e 0)')
    p = Programma([vb, pb / PASSI_LR10 if tx else pb] + [sb + piu_b - S_LR10] * 5 + [v4] + [s4 + piu_4 - S_LR10] * 10, True)
    q, s4, tx = q / 100, s4 + piu_4 + DP + AGENDA, tx or TX_LR10[1]
    tb, tc, t2 = b(p, tx * fb, q, sb + piu_b) / fb, c(p, tx * f4, distanza / 100, s=s4) / f4, c2(p, tx * f4) / f4
    r = tb / tc + 1e-9          # un R o un margine esatto non deve scendere per l'arrotondamento
    mb, mc, m2 = (1e6 / x / OBIETTIVO + 1e-9 for x in (tb, tc, t2))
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
    print(f'lr10, pesante: R {tronca(r)}; margine: B {tronca(mb)}, v4 {tronca(mc)}, v4 con due cicli in volo {tronca(m2)}. Scelta: {scelta}')


if len(sys.argv) > 1:
    if len(sys.argv) not in (10, 12, 13):
        sys.exit('servono 9 numeri: clock v4, clock B; di B: VCPL, ultimo invio, scambio, passi di consegna; della v4: VCPL, distanza, scambio; '
                 'più, se misurate, le crescite dello scambio di B e della v4 per lr10; più il trasporto in µs, se i numeri sono di lr10 vero')
    for u in sys.argv[1:]:
        if not re.fullmatch(r'-?[0-9]+([.][0-9]+)?', u):
            sys.exit(f'non è un numero: {u}')
    if len(sys.argv) == 13 and float(sys.argv[12]) == 0:
        sys.exit('trasporto in µs: 1-100')
    misurato(*map(float, sys.argv[1:]))
    sys.exit()

DATI = [r.split() for r in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'dati.txt')) if r[0] != '#']
P64 = [Programma([*map(int, r[2:])]) for r in DATI if r[0] == '96']                       # Rocket 64 core, 96 core per FPGA
LR = {k: [Programma([*map(int, r[2:])], True) for r in DATI if r[0] == k] for k in ('96', '80')}     # lr10 con 320 e 266 core: stesso carico per core
LR10 = LR['96'] + LR['80']
CASI = [(p, i) for p in P64 for i in (0, 1)]
NOME = ('leggero', 'pesante')
PES = TX_LR10[1] * MHZ


def margini(periodi):
    return campo([1e6 * MHZ / x / OBIETTIVO for x in periodi])


print('1. X (cicli) e punto del calcolo entro cui deve partire l\'ultimo valore perché la v4 nasconda tutto, con d = 0 (scambio di quando partono entro il 40 %, il più lungo)')
for i in (0, 1):
    for nome, x in (('misurato', lambda p: p.s4[0.4] + DP + AGENDA), ('del caricatore', lambda p: p.k4[0.4])):
        print(f'{NOME[i]}, X {nome}: ' + '; '.join(f'VCPL {p.v4}: {TX_64[i] * MHZ + x(p) + 1e-6:.0f}, {100 * (1 - (L + TX_64[i] * MHZ + x(p)) / p.v4):.0f} %' for p in P64))

print('2. Rocket 64 core, 250 MHz: kHz')
for p, i in sorted(CASI, key=lambda z: z[1]):
    tx = TX_64[i] * MHZ
    print(f'{NOME[i]}, VCPL {p.vb} e {p.v4}: A {1000 * MHZ / a(p, tx):.1f}; B al massimo {1000 * MHZ / meglio(b, p, tx):.1f}; C al massimo {1000 * MHZ / meglio(c, p, tx, 0.4):.1f}')
print('C/A al massimo: ' + campo([a(p, TX_64[i] * MHZ) / meglio(c, p, TX_64[i] * MHZ, 0.4) for p, i in CASI]))
print(f'C/A al massimo, senza contare due volte le righe ({RIGHE[0] * MHZ:.0f}-{RIGHE[1] * MHZ:.0f} cicli): '
      + campo([(a(p, TX_64[i] * MHZ) - RIGHE[i] * MHZ) / p.v4 for p, i in CASI]))
print('un Vcycle alla volta con V = 2, contro A: tempo ' + campo([2 * p.v4 / a(p, TX_64[i] * MHZ) for p, i in CASI]) + ' volte; una fermata calcolata tardi: '
      f'fino a {max((p.v4 + TX_64[i] * MHZ + p.s4[0.4] + DP + AGENDA) / p.v4 for p, i in CASI):.1f} volte')

print('3. Rocket 64 core, 250 MHz: rapporti di velocità')
for q in Q:
    r = {n: [] for n in ('B/A', 'C/A', 'C/B', 'C/B d 20', 'C/B d 40', 'C/B X caricatore', 'C/B +10', 'C/B d 20 +10', 'C/B X caricatore +10')}
    for p, i in CASI:
        tx = TX_64[i] * MHZ
        pa, pb = a(p, tx), b(p, tx, q)
        for n, y in (('B/A', pa / pb), ('C/A', pa / c(p, tx, q)), ('C/B', pb / c(p, tx, q)), ('C/B d 20', pb / c(p, tx, q, 0.2)), ('C/B d 40', pb / c(p, tx, q, 0.4)),
                     ('C/B X caricatore', pb / c(p, tx, q, s=p.k4[q])), ('C/B +10', pb / c(p, tx, q, 0.0, 1.1)), ('C/B d 20 +10', pb / c(p, tx, q, 0.2, 1.1)),
                     ('C/B X caricatore +10', pb / c(p, tx, q, 0.0, 1.1, s=p.k4[q]))):
            r[n].append(y)
    print(f'q {100 * q:.0f} %: ' + '; '.join(f'{n} {campo(x)}' for n, x in r.items()))

print('4. lr10, margine sull\'obiettivo di 27,81 kHz (sopra 1 ci arriva), 250 MHz, A2 toglie')
for k, core in (('96', 320), ('80', 266)):
    for i in (0, 1):
        tx = TX_LR10[i] * MHZ
        fuori = [f'A {margini(a(p, tx) for p in LR[k])}']
        for q in Q:
            fuori += [f'B q {100 * q:.0f} {margini(b(p, tx, q) for p in LR[k])}'] + [f'C d {100 * d:.0f} q {100 * q:.0f} {margini(c(p, tx, q, d) for p in LR[k])}' for d in (0.0, 0.2, 0.4)]
        print(f'{core} core, {NOME[i]}: ' + '; '.join(fuori))

print('4b. lr10, 320 core, pesante, se A2 non toglie niente ma VCPL resta quello di A2 (scambio della matrice di oggi)')
tx = TX_LR10_NO * MHZ
unica = SCAMBIO_OGGI - RACCOLTA_OGGI + -(-VALORI_OGGI // 8)
for nome, s, meta in (('macchina di oggi', SCAMBIO_OGGI, 1), ('16 parole per passo invece di 8 (metà dei cicli)', SCAMBIO_OGGI, 2),
                      ('ogni valore raccolto una volta sola', unica, 1), ('tutte e due', unica, 2)):
    x = s / meta * F_LR10                                       # qui raccolta e consegna sono piene: crescono come i valori
    pp = [Programma([p.vb, PASSI_OGGI / meta * F_LR10 / PASSI_LR10] + [x - S_LR10] * 5 + [p.v4] + [x - S_LR10] * 10, True) for p in P64]
    print(f'{nome}: A {margini(a(p, tx) for p in pp)}; ' + '; '.join(f'B q {100 * q:.0f} {margini(b(p, tx, q) for p in pp)}' for q in (0.2, 0.4, 0.6))
          + ''.join(f'; C d {100 * d:.0f} q {100 * q:.0f} {margini(c(p, tx, q, d) for p in pp)}' for d in (0.0, 0.2) for q in (0.4, 0.6)) + f'; C con V = 2 {margini(c2(p, tx) for p in pp)}')

print('4c. La regola: R = C/B su lr10, 266 e 320 core, pesante, A2 toglie, il più basso fra i sei programmi')


def regola(q, d, cresce, **altro):
    return min(b(p, PES, q) / c(p, PES, q, d, cresce, **altro) for p in LR10)


for g in (1.0, 1.05, 1.1):
    print(f'+{100 * (g - 1):.0f} %: ' + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} {regola(q, d, g):.2f}' for q in Q for d in (0.0, 0.2, 0.4)))
print('+0 %, compilato con l\'X prudente del caricatore: '
      + '; '.join(f'q {100 * q:.0f} d {100 * d:.0f} {min(b(p, PES, q) / c(p, PES, q, d, s=p.k4[q]) for p in LR10):.2f}' for q in Q for d in (0.0, 0.2)))
print(f'C/A al massimo, stesso caso: {campo([a(p, PES) / meglio(c, p, PES, 0.4) for p in LR10])}')
QDG = [(q, d, g) for q in Q for d in (0.0, 0.2, 0.4) for g in (1.0, 1.05, 1.1)]
print(f'con il tratto lungo della catena ({ARCO} cicli) R scende al massimo di {max(regola(*k) - regola(*k, catena=ARCO) for k in QDG):.2f}; a +0 % e d almeno 20 % il più basso è '
      f'{min(regola(*k, catena=ARCO) for k in QDG if k[1] and k[2] == 1):.2f}')
print(f'C con V = 2, stesso caso, margine: {margini(c2(p, PES) for p in LR10)}; B se manda tutto entro il 20 % del calcolo: {margini(b(p, PES, 0.2) for p in LR10)}')

print(f'5. Clock della v4, in % di quello del core di oggi (250 MHz), che dà R = {SOGLIA}')
for g in (1.0, 1.05, 1.1):
    f = []
    for q in Q:
        for d in (0.0, 0.2):
            clock = []
            for p in LR10:
                t = b(p, PES, q) / MHZ / SOGLIA                             # µs che la v4 può metterci
                clock.append(max(p.v4 * g / t, (max((q - d) * p.v4 * g, CATENA + L) + L + p.s4[q] + DP + AGENDA) / (t - TX_LR10[1])))
            f.append(f'q {100 * q:.0f} d {100 * d:.0f} {100 * max(clock) / MHZ:.0f} %')
    print(f'+{100 * (g - 1):.0f} %: ' + '; '.join(f))

print('5b. Clock minimo (MHz) per arrivare all\'obiettivo su lr10, 266 e 320 core, pesante, A2 toglie')
t = 1e6 / OBIETTIVO
for q in Q:
    fb = [min(max((p.vb + PREP + p.pb + 4 * LOTTI) / t, (max(q * p.vb, ARCO) + L + p.sb[q] + PREP) / (t - TX_LR10[1])), (p.vb + PREP + p.sb[1.0]) / (t - TX_LR10[1])) for p in LR10]
    print(f'q {100 * q:.0f}: B {campo(fb, 0)}; ' + '; '.join(
        f'C d {100 * d:.0f} ' + campo([max(p.v4 / t, (max((q - d) * p.v4, CATENA + L) + L + p.s4[q] + DP + AGENDA) / (t - TX_LR10[1])) for p in LR10], 0) for d in (0.0, 0.2)))
print('C con V = 2: ' + campo([max(p.v4 / t, (CATENA + L + L + p.s4[1.0] + DP + AGENDA) / (t - TX_LR10[1])) for p in LR10], 0))

print('6. BRAM36 di un core per FPGA grandi, memoria dati nelle URAM (N4-MEMORIA.md: 4 per core), su 2016')
for n in (266, 320):
    print(f'{n} core: oggi con il buffer XSEND nelle BRAM {n * 8}; B, buffer da 512 e tabelle dello scambio {n * 4 + n // 2 + 88}; v4 {n * 5 + 88}')
print('LUT in più con il banco della rete da 512 registri invece di 256 (n4-memoria/BANCO-DIVISO.md: 1.076 per core invece di 540): '
      + '; '.join(f'{n} core {n * (1076 - 540)}' for n in (266, 320)))

print('7. Giorni da senior che mancano per 8 FPGA (STIMATI) e soldi delle sintesi')
LAVORI = (('misura di q, d, VCPL e scambio', 0, 1.5, 1.5), ('scambio fra FPGA nella CL (PCIM)', 5, 5, 5), ('scambio veloce nel core di oggi', 5, 5, 0),
          ('attacco del core alla shell', 0, 0, 2), ('compilatore per 8 FPGA', 3, 6, 10), ('programma host', 11.5, 11.5, 14.5), ('comandi AWS', 0.5, 0.5, 1),
          ('programma e memoria nelle URAM, per lr10', 1, 1, 1))
for nome, *g in LAVORI:
    print(f'{nome}: A {g[0]:g}, B {g[1]:g}, C {g[2]:g}')
print('totale: ' + ', '.join(f'{n} {sum(x[j + 1] for x in LAVORI):g}' for j, n in enumerate('ABC')))
for h in (6, 11, 16):
    e = EURO_H * h
    print(f'una sintesi da {h} h: {e:.2f} euro; 30: {30 * e:.0f} euro; 20 della fase 4: {20 * e:.0f} euro')
