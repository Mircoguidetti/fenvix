#!/usr/bin/env python3
"""Metodo B (indipendente dall'heap dump): byte freddi calcolati dal fsimage XML.
Conta, per ogni file NON in una cartella dt=2026-11-19/20 (cartelle calde):
  - nome  byte[]      = allinea8(16 + lunghezza UTF-8 del nome)      (JDK 21 + ZGC: header array 16 B; ZGC NON usa oops compressi -> riferimenti da 8 B)
  - BlockInfo[]       = allinea8(16 + 8 * numero blocchi)
  - oggetto INodeFile = dimensione presa dall'istogramma (bytes/istanze), passata dopo: qui si contano solo i file.
Estensione: cartelle dt= fredde: nome byte[] + ArrayList (32 B) + Object[] con capacita' di ArrayList
  (capacita' iniziale 2 = INodeDirectory.DEFAULT_FILES_PER_DIRECTORY, riga 72; cresce c+max(1,c/2): 2,3,4,6,9,13,...).
  L'oggetto INodeDirectory stesso si aggiunge dopo con la dimensione dall'istogramma.
Uscita: JSON con i conteggi. Uso: cold_from_xml.py <fsimage.xml> <out.json>"""
import json, re, sys
a8 = lambda x: (x + 7) // 8 * 8
HOTD = int(__import__("os").environ.get("HOTD", "2"))  # ultime HOTD date su 20 = calde
HOT = tuple("dt=2026-11-%02d" % d for d in range(21 - HOTD, 21))
rin = re.compile(r"<inode><id>(\d+)</id><type>(FILE|DIRECTORY)</type><name>([^<]*)</name>")
rdir = re.compile(r"<directory><parent>(\d+)</parent>(.*)</directory>")
rch = re.compile(r"<child>(\d+)</child>")
files = {}; dirname = {}
hotdirs = set(); dtdirs = {}
for line in open(sys.argv[1], encoding="utf-8"):
    m = rin.match(line)
    if m:
        i, t, name = int(m.group(1)), m.group(2), m.group(3)
        nb = len(name.encode("utf-8"))
        if t == "FILE":
            files[i] = (nb, line.count("<block>"))
        else:
            dirname[i] = name
        continue
    m = rdir.match(line)
    if m:
        p = int(m.group(1)); ch = [int(x) for x in rch.findall(m.group(2))]
        name = dirname.get(p, "")
        if name.startswith("dt="):
            dtdirs[p] = (name, ch)
res = dict(files_total=len(files), cold_files=0, hot_files=0, cold_name_bytes=0, cold_blockarr_bytes=0,
           cold_dtdirs=0, cold_dtdir_name_bytes=0, cold_dtdir_arraylist_bytes=0, cold_dtdir_objarr_bytes=0)
def cap(n):
    c = 2
    while c < n: c = c + max(1, c >> 1)
    return c
for p, (name, ch) in dtdirs.items():
    hot = name in HOT
    for c in ch:
        if c not in files: continue
        nb, nblk = files[c]
        if hot: res["hot_files"] += 1
        else:
            res["cold_files"] += 1; res["cold_name_bytes"] += a8(16 + nb); res["cold_blockarr_bytes"] += a8(16 + 8 * nblk)
    if not hot:
        res["cold_dtdirs"] += 1; res["cold_dtdir_name_bytes"] += a8(16 + len(name.encode()))
        res["cold_dtdir_arraylist_bytes"] += 32; res["cold_dtdir_objarr_bytes"] += a8(16 + 8 * cap(len(ch)))
print(json.dumps(res, indent=1)); json.dump(res, open(sys.argv[2], "w"), indent=1)
