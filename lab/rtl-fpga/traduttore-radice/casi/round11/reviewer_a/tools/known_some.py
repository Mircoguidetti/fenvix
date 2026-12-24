"""python3 -I known_some.py K/N : the known circuits listed in touched.txt, with the corrected copy"""
import sys, collections; sys.path.insert(0, "/tmp/rev_g11_a/fix/lab/rtl-fpga/traduttore-radice/front"); import known
rows = [l.rstrip("\n").split("\t") for l in open(known.LIST) if l[0] != "#"]; k, n = map(int, sys.argv[1].split("/")); c = collections.Counter(); bad = 0
import time; end = time.time() + 90
for i in list(map(int, open("/tmp/rev_g11_a/touched.txt").read().split()))[k::n]:
    if time.time() > end: print("TIME"); break
    o, t, _ = known.one(rows[i]); c[o] += 1
    if o != rows[i][5]: bad += 1; print("CASE", rows[i][:2], o, "instead of", rows[i][5], t[:150])
print(dict(c), "not as expected:", bad)
