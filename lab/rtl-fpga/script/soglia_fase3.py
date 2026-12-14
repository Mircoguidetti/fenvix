"""Traguardo della fase 3 legato all'efficienza misurata e alla memoria (rilievi del revisore esterno, giro 2).
Per il 3x su lr10 con 8 FPGA: ciclo RTL <= T = 35,96 us. Istruzioni per FPGA I = 5,12 M x e / 8 (e = cicli-core per
istruzione x86 di Verilator, misurata in fase 2). Con N core a f MHz:
  calcolo:  I / (N f) + t <= T  ->  N >= I / (f (T - t))
  memoria:  I <= (349.082 Kb - 432 Kb N) x 1024 / 64  ->  N <= (349.082 - I x 64 / 1024) / 432
(memoria per core come Manticore: 4 BRAM da 36 Kb + 1 URAM da 288 Kb; 340,9 Mb in tutto, AMD).
Il 3x e' possibile se N minimo <= N massimo. Clock: quelli della shell F2 (250 fisso; 375, 450, 500 extra)."""
import sys
T = 1e3 / (3 * 9.27)
def soglia(e, t, f):
    I = 5.12e6 * e / 8
    nmin = I / (f * (T - t)); nmax = (340.9 * 1024 - I * 64 / 1024) / 432
    return I, nmin, nmax
print("e | scambio us | MHz | istr./FPGA M | core min | core max | 3x possibile")
for e in (1.71, 2.27, 3.42, 4.14, 4.81, 5.5, 6.29):
    for t in (2, 5, 10):
        for f in (250, 375, 450, 500):
            I, a, b = soglia(e, t, f)
            print(f"{e:4.2f} | {t:2d} | {f} | {I/1e6:5.2f} | {a:6.0f} | {b:6.0f} | {'si' if a <= b else 'NO'}")
