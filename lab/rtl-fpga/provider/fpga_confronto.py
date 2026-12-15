"""Confronto provider FPGA (15/12/2026): memoria interna per FPGA e prezzo per FPGA-ora.
Cosa si conta: (1) memoria interna (BRAM + URAM) per FPGA, che limita le istruzioni del motore;
(2) dollari per FPGA-ora sulle istanze con prezzo pubblico. Dati in fpga_dati.csv con fonte."""
import csv, sys, os
d = os.path.dirname(os.path.abspath(__file__))
rows = list(csv.DictReader(open(os.path.join(d, "fpga_dati.csv"))))
print("FPGA | memoria interna Mb | MB | rispetto alla U280")
mem = {}
for r in rows:
    if r["tipo"] != "chip":
        continue
    if r["bram_n"]:
        mb = int(r["bram_n"]) * 36 / 1024 + int(r["uram_n"]) * 288 / 1024
    else:
        mb = float(r["bram_mb"]) + float(r["uram_mb"])
    mem[r["nome"]] = mb
for n, mb in mem.items():
    print(f"{n} | {mb:.1f} | {mb/8:.1f} | {mb/mem['XCU280 (U280)']:.2f}x U280")
print()
print("istanza | FPGA | $/h | $/FPGA-ora")
for r in rows:
    if r["tipo"] != "istanza":
        continue
    print(f"{r['nome']} | {r['fpga']} | {float(r['usd_h']):.4f} | {float(r['usd_h'])/int(r['fpga']):.4f}")
