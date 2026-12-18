#!/usr/bin/env python3
"""Conta le righe della tabella della sezione 1 di CONTROLLO.md per stato (quarta colonna, prima parola).
Secondo modo: conta_stati.awk."""
import re, sys, collections
c = collections.Counter()
for r in open(sys.argv[1]):
    m = re.match(r"\| (\d+) \|", r)
    if m:
        stato = r.split("|")[4].strip().split()[0]
        c[stato] += 1
for k in sorted(c): print(f"{k},{c[k]}")
print(f"totale,{sum(c.values())}")
