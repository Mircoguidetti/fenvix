#!/usr/bin/env python3
"""Secondo modo, indipendente dall'heap dump: dal catalogo (fsimage XML) conta i riferimenti uscenti
che si possono prevedere senza guardare la memoria.
  L2 (file freddi): INodeFile.parent -> cartella dt= (non fredda in L2): 1 per file;
                    BlockInfo[] -> BlockInfo (caldi): 1 per blocco.
  L3 (L2 + cartelle dt= fredde): parent dei file diventa interno; la cartella dt= punta al genitore
                    (cartella della tabella, calda): 1 per cartella.
Non prevede: INode.next (catena della tabella degli INode) e features: si leggono solo dall'heap.
Uso: xml_refs.py <fsimage.xml> <out.json>"""
import json, os, re, sys
HOTD = int(os.environ.get("HOTD", "6"))
HOT = tuple("dt=2026-11-%02d" % d for d in range(21 - HOTD, 21))
rin = re.compile(r"<inode><id>(\d+)</id><type>(FILE|DIRECTORY)</type><name>([^<]*)</name>")
rdir = re.compile(r"<directory><parent>(\d+)</parent>(.*)</directory>")
rch = re.compile(r"<child>(\d+)</child>")
nblk = {}; dirname = {}; dt = {}
for line in open(sys.argv[1], encoding="utf-8"):
    m = rin.match(line)
    if m:
        i, t, name = int(m.group(1)), m.group(2), m.group(3)
        if t == "FILE": nblk[i] = line.count("<block>")
        else: dirname[i] = name
        continue
    m = rdir.match(line)
    if m:
        p = int(m.group(1))
        if dirname.get(p, "").startswith("dt="):
            dt[p] = [int(x) for x in rch.findall(m.group(2))]
r = dict(cold_files=0, cold_dtdirs=0, L2_parent_out=0, L2_blocks_out=0, L3_dir_parent_out=0)
for p, ch in dt.items():
    if dirname[p] in HOT: continue
    r["cold_dtdirs"] += 1; r["L3_dir_parent_out"] += 1
    for c in ch:
        if c in nblk:
            r["cold_files"] += 1; r["L2_parent_out"] += 1; r["L2_blocks_out"] += nblk[c]
r["L2_predicted_out"] = r["L2_parent_out"] + r["L2_blocks_out"]
r["L3_predicted_out"] = r["L2_blocks_out"] + r["L3_dir_parent_out"]
print(json.dumps(r, indent=1)); json.dump(r, open(sys.argv[2], "w"), indent=1)
