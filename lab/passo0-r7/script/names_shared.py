#!/usr/bin/env python3
"""Controllo: i nomi dei file (byte[]) sono condivisi tra piu' INodeFile? (NameNode usa una cache dei nomi)
Per ogni byte[] usato come nome: quanti file freddi e quanti caldi lo usano.
Dice quanti byte di nomi analyze_hprof.py conta piu' volte e quanti nomi "freddi" sono usati anche da file caldi.
Stessa definizione di caldo/freddo di analyze_hprof.py (cartella dt= tra le ultime HOTD date = calda).
Uso: names_shared.py <snapdir> <out.json>"""
import json, mmap, os, struct, sys
from collections import Counter
d, outp = sys.argv[1], sys.argv[2]
HOTD = int(os.environ.get("HOTD", "6"))
HOT_DIRS = {("dt=2026-11-%02d" % x).encode() for x in range(21 - HOTD, 21)}
def a8(x): return (x + 7) & ~7
f = open(d + "/heap.hprof", "rb"); mm = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
p0 = mm.find(b"\0") + 1 + 4 + 8
U4, U8 = struct.Struct(">I"), struct.Struct(">Q")
TS = {2: 8, 4: 1, 5: 2, 6: 4, 7: 8, 8: 1, 9: 2, 10: 4, 11: 8}
strings = {}; cname = {}; sup = {}; flds = {}
files = []      # (name_id, parent_id)
dirs = {}       # id -> name_id
blen = {}       # byte[] id -> (offset, n)
INF = "org.apache.hadoop.hdfs.server.namenode.INodeFile"; DIRN = "org.apache.hadoop.hdfs.server.namenode.INodeDirectory"
lays = {}
def lay(c):
    if c not in lays:
        out = []; x = c
        while x: out += flds.get(x, []); x = sup.get(x, 0)
        lays[c] = out
    return lays[c]
pp = p0; end = len(mm)
while pp < end:
    tag = mm[pp]; ln = U4.unpack_from(mm, pp + 5)[0]; body = pp + 9; pp = body + ln
    if tag == 0x01: strings[U8.unpack_from(mm, body)[0]] = mm[body + 8: body + ln]; continue
    if tag == 0x02:
        cname[U8.unpack_from(mm, body + 4)[0]] = strings[U8.unpack_from(mm, body + 16)[0]].decode().replace("/", "."); continue
    if tag not in (0x0C, 0x1C): continue
    q = body; e = body + ln
    while q < e:
        st = mm[q]; q += 1
        if st == 0x21:
            oid = U8.unpack_from(mm, q)[0]; c = U8.unpack_from(mm, q + 12)[0]; nb = U4.unpack_from(mm, q + 20)[0]
            nm = cname.get(c)
            if nm == INF or nm == DIRN:
                v = {}; o = q + 24
                for fn, t in lay(c):
                    if t == 2: v[fn] = U8.unpack_from(mm, o)[0]
                    o += TS[t]
                if nm == INF: files.append((v[b"name"], v[b"parent"]))
                else: dirs[oid] = v[b"name"]
            q += 24 + nb
        elif st == 0x23:
            oid = U8.unpack_from(mm, q)[0]; n = U4.unpack_from(mm, q + 12)[0]; t = mm[q + 16]
            if t == 8: blen[oid] = (q + 17, n)
            q += 17 + n * TS[t]
        elif st == 0x22: n = U4.unpack_from(mm, q + 12)[0]; q += 24 + n * 8
        elif st == 0x20:
            c = U8.unpack_from(mm, q)[0]; sup[c] = U8.unpack_from(mm, q + 12)[0]
            o = q + 8 + 4 + 8 * 6 + 4
            k = struct.unpack_from(">H", mm, o)[0]; o += 2
            for _ in range(k): t = mm[o + 2]; o += 3 + TS[t]
            k = struct.unpack_from(">H", mm, o)[0]; o += 2
            for _ in range(k): t = mm[o + 8]; o += 9 + TS[t]
            k = struct.unpack_from(">H", mm, o)[0]; o += 2; fl = []
            for _ in range(k):
                fl.append((strings[U8.unpack_from(mm, o)[0]], mm[o + 8])); o += 9
            flds[c] = fl; q = o
        elif st in (0xFF, 0x05, 0x07): q += 8
        elif st in (0x01, 0x02, 0x03, 0x08): q += 16
        elif st in (0x04, 0x06): q += 12
        else: raise SystemExit("0x%x" % st)
def bn(i): o, n = blen[i]; return mm[o:o + n]
hot = {k for k, v in dirs.items() if v in blen and bn(v) in HOT_DIRS}
cold_use = Counter(); hot_use = Counter()
for nid, par in files:
    (hot_use if par in hot else cold_use)[nid] += 1
size = lambda i: a8(16 + blen[i][1])
r = {}
r["cold_file_name_refs"] = sum(cold_use.values())
r["cold_distinct_names"] = len(cold_use)
r["bytes_counted_per_file"] = sum(size(i) * c for i, c in cold_use.items())       # come analyze_hprof.py
r["bytes_distinct_names"] = sum(size(i) for i in cold_use)
r["bytes_double_counted"] = r["bytes_counted_per_file"] - r["bytes_distinct_names"]
shared_hot = [i for i in cold_use if i in hot_use]
r["names_used_by_cold_and_hot"] = len(shared_hot)
r["bytes_names_used_by_cold_and_hot"] = sum(size(i) for i in shared_hot)
r["bytes_names_only_cold"] = r["bytes_distinct_names"] - r["bytes_names_used_by_cold_and_hot"]
r["names_shared_by_2plus_cold_files"] = sum(1 for c in cold_use.values() if c > 1)
r["examples_shared"] = [bn(i).decode(errors="replace") for i in sorted(shared_hot, key=lambda i: -cold_use[i])[:5]]
json.dump(r, open(outp, "w"), indent=1); print(json.dumps(r, indent=1))
