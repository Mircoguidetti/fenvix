"""Caso A (un test lungo alla volta): velocità dell'approccio spaziale rispetto al MIGLIOR Verilator dello stesso
articolo (Manticore: il più veloce tra 1 thread e multithread su tutte e tre le macchine i7, Xeon, EPYC; WaferSim:
1 thread su Xeon, l'unico in tabella), più la frequenza del chip messo direttamente su FPGA (Fmax dopo il routing in
Vivado, tabella WaferSim). Riporta anche la media contro il solo Verilator multithread su EPYC (quella dell'articolo).
I costi sono nel caso B (script/regressione.py)."""
import csv, math, sys
v = {}
for r in csv.reader(l for l in open(sys.argv[1] + "/velocita.csv") if not l.startswith("#")):
    v[(r[0], r[1], r[2], r[3])] = float(r[4])
def geo(x): return math.exp(sum(map(math.log, x)) / len(x))
for art in ("manticore", "wafersim"):
    rap, rap_mt = [], []
    for (a, d, m, h), khz in sorted(v.items()):
        if a != art or m != "spaziale": continue
        base = max(x for (a2, d2, m2, h2), x in v.items() if a2 == a and d2 == d and m2.startswith("verilator"))
        rap.append(khz / base)
        riga = f"{art:9} {d:10} spaziale/miglior_verilator={khz/base:6.2f}x"
        if (a, d, "verilator_mt", "epyc") in v:
            rap_mt.append(khz / v[(a, d, "verilator_mt", "epyc")])
        f = [x for (a2, d2, m2, h2), x in v.items() if a2 == a and d2 == d and m2 == "fpga_diretta"]
        if f: riga += f"  fpga_diretta(Fmax)/verilator={f[0]/base:6.0f}x"
        print(riga)
    print(f"{art}: media geometrica contro il miglior Verilator = {geo(rap):.2f}x su {len(rap)} design")
    if rap_mt: print(f"{art}: media geometrica contro Verilator MT su EPYC = {geo(rap_mt):.2f}x (articolo: 2.07)")
    print()
