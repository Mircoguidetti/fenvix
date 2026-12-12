#!/usr/bin/env python3
"""Scrive i byte freddi L2 SENZA doppioni (ogni oggetto una sola volta, in ordine di indirizzo), presi dalla
copia della memoria vera (heap.mem), usando la lista di oggetti di outrefs.py (righe "O indirizzo dimensione").
E' lo stesso formato di cold.bin di analyze_hprof.py, ma un nome condiviso da piu' file compare una volta sola.
Uso: dedup_bin.py <snapdir> <dump.L2> <out.bin>"""
import bisect, json, mmap, sys
d, dump, outp = sys.argv[1:4]
meta = json.load(open(d + "/heap.mem.json")); starts = [m[0] for m in meta]
hm = open(d + "/heap.mem", "rb"); mem = mmap.mmap(hm.fileno(), 0, access=mmap.ACCESS_READ)
def off(a):
    i = bisect.bisect_right(starts, a) - 1; s, e, o = meta[i]
    assert s <= a < e; return o + a - s
w = open(outp, "wb"); n = tot = 0; prev = -1
for l in open(dump):
    if l[0] != "O": continue
    _, a, s = l.split(); a, s = int(a), int(s)
    assert a > prev; prev = a          # ordine crescente, nessun doppione
    o = off(a); assert off(a + s - 1) == o + s - 1
    w.write(mem[o:o + s]); n += 1; tot += s
w.close(); print(json.dumps(dict(oggetti=n, bytes=tot)))
