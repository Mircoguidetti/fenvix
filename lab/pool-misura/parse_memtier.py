#!/usr/bin/env python3
"""Legge l'uscita testo di memtier_benchmark e stampa: ops_s p50_ms p99_ms avg_ms (riga Totals)."""
import sys
hdr = None
for line in open(sys.argv[1], errors="replace"):
    t = line.split()
    if t and t[0] == "Type":
        hdr = t
    if t and t[0] == "Totals" and hdr:
        # intestazione: Type Ops/sec Hits/sec Misses/sec Avg. Latency p50 Latency p99 Latency p99.9 Latency KB/sec
        names = [h for h in hdr if h != "Latency"]
        v = dict(zip(names, t))
        def g(k):
            return v.get(k, "NA").replace("-", "NA") if v.get(k) != "---" else "NA"
        out = [g("Ops/sec"), g("p50"), g("p99"), g("Avg.")]
if "out" in dir():
    print(" ".join(out))
else:
    print("NA NA NA NA")
