"""Conti sulle due idee "oltre la velocita'" (22/12/2026). STIMATO, dai dati qui sotto.
Riga di riferimento: ore di simulazione RTL piu' veloci di Verilator, dentro la CI, a startup di chip.
Cosa si conta:
 A. "chi ha rotto il test": il tempo di UN passo della ricerca (compilare una versione del chip e rifare il test rotto)
    per noi, per Verilator e per chi rifa' la sintesi su FPGA; e la lunghezza del test da cui conviene ognuno.
 B. "saltare l'avvio": quanto lavoro si toglie se N test con lo stesso avvio partono da uno stato salvato.
Dati: compilazione nostra 2.202-2.711 s (MISURATO, Rocket 64 core, somma di corse diverse) e Verilator 377 s (STIMATO),
aziende-ai/ANALISI.md; Verilator su lr10 9,27 kHz (RIPORTATO, Parendi tab. 3); noi 27,8 kHz (3 volte, TRAGUARDO del piano,
non misurato) o 1,94 volte (STIMATO, basso della forbice in studi/prezzi/PREZZI.md); sintesi FPGA "a few hours"
(DICHIARATO, documentazione FireSim, 4 core): qui 2 e 4 h; la corsa sulla FPGA si conta 0 s, a favore loro."""
from math import ceil, log2

V = 9270.0
CV = 377.0
print("A1. pareggio noi / Verilator in un passo (una compilazione, un test)")
for c in (2202.0, 2711.0):
    for s in (3.0, 1.94):
        cicli = (c - CV) / (1 / V - 1 / (s * V))
        print(f"  comp {c:.0f} s, {s:.2f} volte: {cicli/1e6:.1f} milioni di cicli = {cicli/V/60:.0f} min di Verilator")
print("A2. fino a che test battiamo la sintesi su FPGA (corsa sulla FPGA contata 0)")
for c in (2202.0, 2711.0):
    for h in (2.0, 4.0):
        for s in (3.0, 1.94):
            cicli = (h * 3600 - c) * s * V
            print(f"  comp {c:.0f} s, sintesi {h:.0f} h, {s:.2f} volte: {cicli/1e6:.0f} milioni di cicli")
print("A3. ricerca intera, 16 versioni sospette, una dopo l'altra (ore); comp nostra 2.711 s, 3 volte, sintesi 3 h")
passi = ceil(log2(16))
for m in (1, 10, 30, 100, 300, 1000):
    t = m * 1e6
    noi = passi * (2711 + t / (3 * V)) / 3600
    ver = passi * (CV + t / V) / 3600
    fpga = passi * 3.0
    print(f"  test {m:4d} M cicli: passi {passi}, noi {noi:6.2f}  Verilator {ver:7.2f}  sintesi FPGA almeno {fpga:5.2f}")
print("A4. come A3 ma con le due corse di riprova dei due estremi (versione buona e rotta), gia' compilati dalla CI")
for m in (10, 30, 100, 300):
    t = m * 1e6
    noi = (passi * 2711 + (passi + 2) * t / (3 * V)) / 3600
    ver = (passi * CV + (passi + 2) * t / V) / 3600
    print(f"  test {m:4d} M cicli: noi {noi:6.2f}  Verilator {ver:7.2f}")
for c in (2202.0, 2711.0):
    for s in (3.0, 1.94):
        cicli = passi / (passi + 2) * (c - CV) / (1 / V - 1 / (s * V))
        print(f"  pareggio, comp {c:.0f} s, {s:.2f} volte: {cicli/1e6:.1f} milioni di cicli")
print("A5. come A2 ma con le due corse di riprova: fino a che test battiamo la sintesi (corsa sulla FPGA 0)")
for c in (2202.0, 2711.0):
    for h in (2.0, 4.0):
        for s in (3.0, 1.94):
            cicli = passi / (passi + 2) * (h * 3600 - c) * s * V
            print(f"  comp {c:.0f} s, sintesi {h:.0f} h, {s:.2f} volte: {cicli/1e6:.0f} milioni di cicli")
print("A6. soglia di 30 M cicli con la riprova: di quanto la nostra compilazione puo' superare quella di Verilator")
for s in (3.0, 1.94):
    print(f"  {s:.2f} volte: al piu' {(passi + 2) / passi * 30e6 * (1 / V - 1 / (s * V)):.0f} s (oggi {2202-CV:.0f}-{2711-CV:.0f} s)")
print("B1. fattore di lavoro tolto G = N(a+r)/(a+N r), a = quota di avvio, r = 1-a")
for n in (10, 100):
    for a in (0.2, 0.5, 0.8, 0.9):
        print(f"  N {n:3d}, avvio {a*100:.0f}%: G {n/(a+n*(1-a)):.2f}")
print("B2. controllo sul caso pubblicato da Mentor: 1.000 test da 10 h, 2 h di avvio, 20 macchine")
prima = 1000 * 10 / 20
dopo = (2 + 1000 * 8) / 20
print(f"  prima {prima:.0f} h, dopo {dopo:.0f} h (dichiarato da loro: circa 402), tolto {100*(1-dopo/prima):.0f}%")
print("B3. stesso chip, 100 test da 10 M cicli, avvio 80%: ore su una macchina, compilazione una volta")
n, tot, a = 100, 10e6, 0.8
lungo, corto = n * tot, a * tot + n * (1 - a) * tot
for nome, c, vel in (("Verilator", CV, V), ("noi 3 volte", 2711.0, 3 * V)):
    print(f"  {nome:12s} con ripristino da 60 s a test: {(c + corto/vel + n*60)/3600:6.2f}")
    print(f"  {nome:12s} (ripristino 0 s) senza {(c + lungo/vel)/3600:6.2f}  con {(c + corto/vel)/3600:6.2f}")
noi0, noi60 = (2711 + corto / (3 * V)) / 3600, (2711 + corto / (3 * V) + n * 60) / 3600
print(f"B4. Verilator senza avvio salvato contro noi con: {(CV + lungo/V)/3600/noi0:.1f} volte, {(CV + lungo/V)/3600/noi60:.1f} con 60 s a test")
print("C. ore di lavoro (somma delle righe del documento)")
for nome, righe in (("saltare l'avvio", ((2, 3), (1, 2), (2, 3), (3, 4), (3, 4))),
                    ("chi l'ha rotto, minima", ((2, 3), (1, 2), (2, 3))),
                    ("chi l'ha rotto, completa", ((2, 3), (1, 2), (2, 3), (3, 4), (2, 3), (3, 4)))):
    print(f"  {nome}: {sum(x for x, _ in righe)}-{sum(y for _, y in righe)} h")
