#!/usr/bin/env python3
"""Dimensione della lista dei riferimenti uscenti in tre codifiche, dal dump di outrefs.py (DUMP).
Per ogni pagina fredda (2 MB di freddi in fila): bersagli distinti, ordinati.
  a) 8 byte per bersaglio (indirizzo intero)
  b) 4 byte per bersaglio (scostamento nell'heap / 8: basta fino a 32 GB di heap)
  c) differenze tra bersagli consecutivi in parole da 8 byte, codificate a lunghezza variabile
     (varint: 7 bit per byte), il primo bersaglio della pagina come differenza da 0 rispetto all'inizio dell'heap.
Uso: list_size.py <dump.L3> <out.json>"""
import json, sys
P = 2 << 20
def varint_len(x):
    n = 1
    while x >= 128: x >>= 7; n += 1
    return n
pages = []; cur = set(); used = 0; minaddr = None
for line in open(sys.argv[1]):
    t, *v = line.split()
    if t == "O":
        s = int(v[1])
        if used + s > P: pages.append(cur); cur = set(); used = 0
        used += s
    else:
        a = int(v[0]); cur.add(a); minaddr = a if minaddr is None or a < minaddr else minaddr
pages.append(cur)
base = min(minaddr, 0) if False else (minaddr >> 21) << 21   # inizio della prima pagina con un bersaglio
n = sum(len(p) for p in pages); c = 0
for p in pages:
    prev = base
    for a in sorted(p):
        c += varint_len((a - prev) >> 3); prev = a
r = dict(pages=len(pages), entries=n, bytes_8=n * 8, bytes_4=n * 4, bytes_varint=c, varint_bytes_per_entry=c / n)
json.dump(r, open(sys.argv[2], "w"), indent=1); print(json.dumps(r, indent=1))
