"""D4 con i numeri di stanotte (../CONFRONTO-D4.md): lr10 vero, e il Rocket a 64 core con i calendari di quota-scambio. Stesse strade e formule di
conti_d4.py; qui i numeri sono presi dai file degli altri lavori, non più stimati dal 64 core. Rifatto in un altro modo in lr10_vero.awk.
Uso: python3 lr10_vero.py     (uscita salvata in lr10_vero.txt; `sh prova_casi.sh` controlla che python e awk dicano lo stesso)"""
MHZ, VERILATOR = 250, 9270          # clock IPOTIZZATO; Hz del miglior Verilator su lr10 (PIANO-v4.md §2, RIPORTATO)
L, PREP = 14, 4                     # latenza; cicli fra due Vcycle nel core di oggi. Decisione e agenda della v4 sono già dentro il conto del caricatore
CONSEGNA = 28                       # 7 lotti in arrivo, 4 cicli l'uno, nella strada B
# --- lr10 senza stato morto, 266 core per FPGA
VCPL = (3074, 3164)                 # MISURATO, due divisioni: ../../lr10-fnxir/RISULTATI-LR10.md §4
TX = (2.74, 6.38)                   # µs, STIMATO, leggero e pesante: stesso file
DENTRO, PASSI = 693, 147            # scambio dentro la macchina e passi di consegna: i più alti del conto del caricatore, un limite alto (lr10_scambio.txt)
CATENA = 99 * 14                    # la fila di istruzioni più lunga di lr10, 99 (o8-memorie/RISULTATI-O8.md §2). IPOTESI: con i viaggi fra i core può essere di più
XRCV = 1.024                        # quanto si allunga il programma della v4, il più alto dei 6 misurati sul 64 core (xrcv.txt)
# --- Rocket 64 core, 96 core per FPGA, compilazioni a0, a1, a2, MISURATI: ../../quota-scambio/RISULTATI.md §1, §2 e §4
X64 = {'lento': 2666, 'veloce': 1700}
V4 = {'lento': (4690, 4696, 4679), 'veloce': (4163, 4643, 4327)}
B64 = {'lento': (5080, 5131, 5057), 'veloce': (4114, 4606, 4258)}       # da un inizio all'altro; X comprende già la consegna
CALCOLO = (3826, 4686, 4095)                                            # stessa divisione, mandando alla fine: è il programma di A
LUNGA = (4005, 4606, 4258)                                              # la FPGA che calcola di più nei calendari di B: lab/rtl-fpga/quota-scambio/risultati/core-di-oggi-a*.txt
PASSI64 = (378, 354, 361)                                               # passi di consegna, dati.txt, 96 core


def a(v, tx):
    return v + PREP + tx + DENTRO


def b(v, tx, q):
    return min(a(v, tx), PREP + max(v + PASSI + CONSEGNA, max(q * v, CATENA) + L + tx + DENTRO))


def c(v, tx, q, d):
    v *= XRCV
    return max(v, max((q - d) * v, CATENA + L) + L + tx + DENTRO)


def campo(x, n=1):
    return f'{min(x):.{n}f}-{max(x):.{n}f}'


def volte(cicli):
    return campo([1e6 * MHZ / x / VERILATOR for x in cicli])


def clock(strada):                  # MHz che servono per 3 volte Verilator, caso pesante, divisione peggiore: cicli(clock) = clock x tempo
    lo, hi = 1.0, 1000.0
    for _ in range(60):
        m = (lo + hi) / 2
        lo, hi = (lo, m) if max(strada(v, TX[1] * m) for v in VCPL) * 1e6 / m <= 1e12 / (3 * VERILATOR) else (m, hi)
    return f'{hi:.0f}'


STRADE = [('A', lambda q, d: a)] + [('B', lambda q, d: lambda v, t: b(v, t, q)), ('v4 d 0', lambda q, d: lambda v, t: c(v, t, q, 0)), ('v4 d 20', lambda q, d: lambda v, t: c(v, t, q, .2))]
print('1. lr10 vero, 266 core per FPGA, 250 MHz: quante volte il miglior Verilator')
for nome, t in zip(('leggero', 'pesante'), TX):
    for q in (.4, .6, .8, 1.0):
        print(f'{nome}, q {100 * q:.0f} %: ' + '; '.join(f'{n} {volte([s(q, 0)(v, t * MHZ) for v in VCPL])}' for n, s in STRADE))
print('   v4 contro B a pari clock: ' + '; '.join(f'd {100 * d:.0f} % ' + campo([b(v, t * MHZ, q) / c(v, t * MHZ, q, d) for v in VCPL for t in TX for q in (.4, .6, .8, 1.0)], 2) for d in (0, .2, .4)))
print('2. Clock che serve per arrivare a 3 volte, caso pesante, divisione peggiore (MHz)')
for q in (.4, .6, .8, 1.0):
    print(f'q {100 * q:.0f} %: ' + '; '.join(f'{n} {clock(s(q, 0))}' for n, s in STRADE))
XRCV = 1.07                         # come se il programma della v4 si allungasse del 7 %: il caso a0 di quota-scambio, 3.826 -> 4.094
print(f'q 100 %, v4 d 0, programma più lungo del 7 %: {clock(lambda v, t: c(v, t, 1.0, 0))}')
print('3. Rocket a 64 core: cicli per ogni ciclo del chip (a0, a1, a2) e quante volte va più veloce la v4 a pari clock')
for nome, x in X64.items():
    ca, cb = [v + PREP + x for v in CALCOLO], [max(t, v + p + CONSEGNA) + PREP for t, v, p in zip(B64[nome], LUNGA, PASSI64)]
    print(f'{nome}: A {ca[0]} {ca[1]} {ca[2]}; B {cb[0]} {cb[1]} {cb[2]}; v4 {V4[nome][0]} {V4[nome][1]} {V4[nome][2]}; '
          f'v4 contro A {campo([y / z for y, z in zip(ca, V4[nome])], 2)}; v4 contro B {campo([y / z for y, z in zip(cb, V4[nome])], 2)}')
print('4. Gli altri numeri della carta su lr10, 266 core')
XRCV, FINI = 1.024, [x / 100 for x in range(20, 101)]
OSPITE = (25.23, 26.65)             # µs, lo scambio fatto dal programma dell'host (BAR4): il più basso e il più alto di otto-senza-morti*-k266-coppie.txt
print(f"scambio fatto dall'host, 250 MHz: A {volte([a(v, t * MHZ) for v in VCPL for t in OSPITE])}; ultimo invio che basta per 3 volte (%): " + '; '.join(
    f'{n} {100 * max(q for q in FINI if all(1e6 * MHZ / s(q, 0)(v, OSPITE[1] * MHZ) / VERILATOR >= 3 for v in VCPL)):.0f}' for n, s in STRADE[1:]))
T3 = 1e6 / 3 / VERILATOR            # la barriera attiva: il trasporto si ricava dai margini 2,64 e 2,40 di RISULTATI-LR10.md §4 (margine = (T3 - trasporto) x clock / VCPL)
print(f'host con la barriera attiva: A {volte([a(v, T3 * MHZ - m * v) for v, m in zip(VCPL, (2.64, 2.40))])}')
for XRCV in (1.024, 1.07):
    p = [min(b(v, t * MHZ, q) / (c(v, t * MHZ * k, q, 0) / k) for v in VCPL for t in TX for q in FINI) for k in (1, .95)]
    print(f'v4 contro B nel caso peggiore, programma x {XRCV}: a pari clock {p[0]:.2f}, con il 95 % del clock {p[1]:.2f}')
XRCV = 1.024
print('v4 contro B nel caso migliore: ' + '; '.join(f'd {100 * d:.0f} % ' + f'{max(b(v, t * MHZ, q) / c(v, t * MHZ, q, d) for v in VCPL for t in TX for q in FINI):.2f}' for d in (.2, .4)))
CATENA = 1850
print(f'fila di 1.850 cicli, pesante, q 40 %: B {volte([b(v, TX[1] * MHZ, .4) for v in VCPL])}; v4 {volte([c(v, TX[1] * MHZ, .4, 0) for v in VCPL])}')
