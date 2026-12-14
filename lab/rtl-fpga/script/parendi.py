"""Caso regressione CI sui SoC Rocket di Chipyard (Parendi su 4 IPU Graphcore, 5.888 core).
Conta: quante volte Parendi e' piu veloce del miglior Verilator a 1 thread (uno per core) e il costo per test
rispetto alla CPU, con i prezzi dell'articolo: IPU-POD4 2,13 $/h, 1 core Azure 0,048 $/h."""
import csv, sys
ipu, core = 2.13, 0.048
print("pareggio: %.1fx un core" % (ipu / core))
for r in csv.reader(l for l in open(sys.argv[1]) if not l.startswith("#")):
    st = max(float(r[1]), float(r[3])); p = float(r[5])
    print(f"{r[0]:5} parendi/1core={p/st:7.1f}x  costo IPU/CPU per test={(ipu/p)/(core/st):5.2f}")
