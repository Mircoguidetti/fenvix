"""Vincolo di memoria interna della VU47P per il motore (rilievo A2 del revisore esterno, giro 1 del piano v2).
Ipotesi (struttura di Manticore, arXiv 2301.09413 app. A.7): per core 4 BRAM da 36 Kb per i registri e 1 URAM da
288 Kb di scratchpad; il resto della memoria interna (70,9 Mb BRAM + 270,0 Mb URAM, AMD) per le istruzioni da 64 bit.
Istruzioni per ciclo RTL di lr10 = 5,12 M istr. x86 (Parendi tab. 3) x e (cicli-core per istr. x86) / 8 FPGA.
Per ogni clock f e scambio t: cerca il numero di core N che permette l'efficienza e piu' alta (peggiore) per il 3x:
  calcolo:  I <= N * f * (35,96 - t)       memoria:  I <= (349.082 Kb - 432 Kb * N) * 1024 / 64."""
T = 1e3 / (3 * 9.27)
TOT_KB = 340.9 * 1024
for f in (250, 375, 450, 500):
    for t in (2, 5, 10):
        best = (0, 0, 0)
        for N in range(50, 800):
            cap = (TOT_KB - 432 * N) * 1024 / 64
            if cap <= 0: break
            I = min(N * f * (T - t), cap)
            e = I * 8 / 5.12e6
            if e > best[0]: best = (e, N, I)
        print(f"{f} MHz, scambio {t:2d} us: efficienza massima ammessa {best[0]:.2f} cicli/istr. x86 con {best[1]} core "
              f"({best[2]/1e6:.2f} M istr. per FPGA)  [Manticore: migliore 1,71, media 6,29]")
