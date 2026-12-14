"""Caso B, regressione CI: tanti test indipendenti, uno per core, Verilator a 1 thread.
Velocità per core: la migliore a 1 thread delle tre macchine dell'articolo (prudente, a sfavore della FPGA).
CPU: c7i.4xlarge 0,714 $/h, 16 vCPU = 8 core fisici -> 0,08925 $/h per test.
F2: f2.6xlarge 1,98 $/h ha anche 24 vCPU = 12 core fisici (listino AWS): su quei core girano altri test Verilator,
quindi alla FPGA si addebita solo 1,98 - 12 * 0,08925 = 0,909 $/h.
Conta: costo per test della FPGA (Manticore) rispetto a 1 core."""
import csv, sys
v = {}
for r in csv.reader(l for l in open(sys.argv[1] + "/velocita.csv") if not l.startswith("#")):
    v[(r[0], r[1], r[2], r[3])] = float(r[4])
core = 0.714 / 8
fpga = 1.98 - 12 * core
print("costo netto FPGA %.3f $/h; pareggio: FPGA %.1fx piu veloce di 1 core" % (fpga, fpga / core))
for (a, d, m, h), s in sorted(v.items()):
    if a != "manticore" or m != "spaziale": continue
    k = max(x for (a2, d2, m2, h2), x in v.items() if a2 == a and d2 == d and m2 == "verilator_1t")
    print(f"{d:6} spaziale/1core={s/k:6.2f}x  FPGA/CPU costo={(fpga/s)/(core/k):6.2f}")
