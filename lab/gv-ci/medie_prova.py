"""Modo 1: mediana dei 3 giri per carico e modo, rapporto gvisor/nativo."""
import csv, statistics, sys
d = {}
for r in csv.DictReader(open(sys.argv[1]), delimiter="\t"):
    d.setdefault((r["carico"], r["modo"]), []).append(float(r["secondi"]))
for c in ("go_std", "py", "git", "forkexec", "cpu", "vuoto"):
    n, g = statistics.median(d[(c, "nativo")]), statistics.median(d[(c, "gvisor")])
    print(f"{c:9s} nativo {n:6.2f}s  gvisor {g:6.2f}s  rapporto {g/n if n else float('nan'):5.2f}x")
