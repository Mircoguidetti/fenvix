#!/usr/bin/env python3
"""Passo 0 (R7), parte B: lista dei riferimenti uscenti delle pagine fredde della NameNode.

Legge l'heap dump (heap.hprof) e l'istogramma (histo.txt) della stessa istantanea usata da
lab/exp2b-namenode-20/script/analyze_hprof.py, con la STESSA definizione di freddo:
  L2 = per ogni INodeFile in una cartella non calda: INodeFile + nome (byte[]) + BlockInfo[]
  L3 = L2 + cartelle data fredde (INodeDirectory + nome + ArrayList dei figli + Object[]).

Cosa conta (per L2 e L3):
  - riferimenti uscenti = campi (o elementi di array) di un oggetto freddo che puntano a un oggetto
    NON freddo; diviso per campo e per classe del bersaglio;
  - lista per pagina = i freddi messi in fila in ordine di indirizzo e tagliati in pagine da 2 MB
    (come farebbe il prodotto); per ogni pagina i bersagli distinti; somma su tutte le pagine;
  - bersagli distinti in tutto l'heap;
  - pagine dell'heap vero (indirizzo >> 21) che contengono almeno un bersaglio, su tutte le pagine
    con oggetti vivi.
Uso: outrefs.py <snapdir> <out.json>
"""
import json, mmap, os, re, struct, sys
from collections import Counter, defaultdict

d, outp = sys.argv[1], sys.argv[2]
HOTD = int(os.environ.get("HOTD", "6"))
HOT_DIRS = {("dt=2026-11-%02d" % x).encode() for x in range(21 - HOTD, 21)}
PAGE_SHIFT = 21  # pagine piccole di ZGC: 2 MB (zGlobals.hpp:35)
PAGE = 1 << PAGE_SHIFT
def a8(x): return (x + 7) & ~7

histo = {}
for l in open(d + "/histo.txt"):
    m = re.match(r"\s*\d+:\s+(\d+)\s+(\d+)\s+(\S+)", l)
    if m: histo[m.group(3)] = (int(m.group(1)), int(m.group(2)))
def isize(cn): return histo[cn][1] // histo[cn][0]
INF = "org.apache.hadoop.hdfs.server.namenode.INodeFile"
DIRN = "org.apache.hadoop.hdfs.server.namenode.INodeDirectory"

f = open(d + "/heap.hprof", "rb"); mm = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
p0 = mm.find(b"\0") + 1
assert struct.unpack_from(">I", mm, p0)[0] == 8
p0 += 4 + 8
U4, U8 = struct.Struct(">I"), struct.Struct(">Q")
TS = {2: 8, 4: 1, 5: 2, 6: 4, 7: 8, 8: 1, 9: 2, 10: 4, 11: 8}
end = len(mm)
strings = {}; cls_name = {}; cls_super = {}; cls_fields = {}

def walk(handler):
    """Scorre tutti i sottorecord dell'heap dump; handler(st, q) per 0x21/0x22/0x23."""
    pp = p0
    while pp < end:
        tag = mm[pp]; ln = U4.unpack_from(mm, pp + 5)[0]; body = pp + 9; pp = body + ln
        if tag == 0x01:
            strings[U8.unpack_from(mm, body)[0]] = mm[body + 8: body + ln]; continue
        if tag == 0x02:
            cid = U8.unpack_from(mm, body + 4)[0]; nid = U8.unpack_from(mm, body + 16)[0]
            cls_name[cid] = strings[nid].decode().replace("/", "."); continue
        if tag not in (0x0C, 0x1C): continue
        q = body; e = body + ln
        while q < e:
            st = mm[q]; q += 1
            if st == 0x21:
                nb = U4.unpack_from(mm, q + 20)[0]; handler(st, q); q += 24 + nb
            elif st == 0x23:
                n = U4.unpack_from(mm, q + 12)[0]; t = mm[q + 16]; handler(st, q); q += 17 + n * TS[t]
            elif st == 0x22:
                n = U4.unpack_from(mm, q + 12)[0]; handler(st, q); q += 24 + n * 8
            elif st == 0x20:
                cid = U8.unpack_from(mm, q)[0]; cls_super[cid] = U8.unpack_from(mm, q + 12)[0]
                o = q + 8 + 4 + 8 * 6 + 4
                ncp = struct.unpack_from(">H", mm, o)[0]; o += 2
                for _ in range(ncp): t = mm[o + 2]; o += 3 + TS[t]
                nst = struct.unpack_from(">H", mm, o)[0]; o += 2
                for _ in range(nst): t = mm[o + 8]; o += 9 + TS[t]
                nf = struct.unpack_from(">H", mm, o)[0]; o += 2
                fl = []
                for _ in range(nf):
                    nid = U8.unpack_from(mm, o)[0]; t = mm[o + 8]; o += 9; fl.append((strings[nid], t))
                cls_fields[cid] = fl; q = o
            elif st in (0xFF, 0x05, 0x07): q += 8
            elif st in (0x01, 0x02, 0x03, 0x08): q += 16
            elif st in (0x04, 0x06): q += 12
            else: raise SystemExit("sottorecord sconosciuto 0x%x" % st)

def layout(cid):
    out = []
    while cid:
        out += cls_fields.get(cid, []); cid = cls_super.get(cid, 0)
    return out
_lay = {}
def lay(cid):
    if cid not in _lay: _lay[cid] = layout(cid)
    return _lay[cid]
def ref_fields(q):
    """[(nome campo, valore)] dei campi riferimento di un'istanza (record 0x21 a offset q)."""
    cid = U8.unpack_from(mm, q + 12)[0]; o = q + 24; out = []
    for (fname, t) in lay(cid):
        if t == 2: out.append((fname.decode(), U8.unpack_from(mm, o)[0]))
        o += TS[t]
    return cid, out

# ---- passata 1: cartelle, INodeFile, array, pagine di tutti gli oggetti vivi ----
INF_C = DIR_C = BIA_C = AL_C = None
inodefile = {}   # oid -> (parent, q)
dirs = {}        # oid -> (name, children, q)
bytearr = {}     # oid -> (q, n)
objarr = {}      # oid -> (q, n, cid)  solo BlockInfo[] e Object[]
pages_all = Counter()
def h1(st, q):
    global INF_C, DIR_C, BIA_C, AL_C
    oid = U8.unpack_from(mm, q)[0]
    pages_all[oid >> PAGE_SHIFT] += 1
    if st == 0x21:
        cid = U8.unpack_from(mm, q + 12)[0]
        if INF_C is None or DIR_C is None:
            nm = cls_name.get(cid)
            if nm == INF: INF_C = cid
            elif nm == DIRN: DIR_C = cid
        if cid == INF_C:
            _, rf = ref_fields(q); r = dict(rf); inodefile[oid] = (r["parent"], q)
        elif cid == DIR_C:
            _, rf = ref_fields(q); r = dict(rf); dirs[oid] = (r["name"], r.get("children", 0), q)
    elif st == 0x23:
        if mm[q + 16] == 8: bytearr[oid] = (q + 17, U4.unpack_from(mm, q + 12)[0])
    else:
        cid = U8.unpack_from(mm, q + 16)[0]
        nm = cls_name.get(cid, "")
        if nm in ("[Lorg.apache.hadoop.hdfs.server.blockmanagement.BlockInfo;", "[Ljava.lang.Object;"):
            objarr[oid] = (q, U4.unpack_from(mm, q + 12)[0], cid)
walk(h1)
print("passata 1: INodeFile %d, cartelle %d, pagine con oggetti %d" % (len(inodefile), len(dirs), len(pages_all)), flush=True)

def bname(bid):
    o, n = bytearr[bid]; return mm[o:o + n]
hot_dir = {k for k, v in dirs.items() if v[0] in bytearr and bname(v[0]) in HOT_DIRS}
cold_date_dirs = [k for k, v in dirs.items() if v[0] in bytearr and bname(v[0]).startswith(b"dt=") and k not in hot_dir]

INF_SIZE = isize(INF); DIR_SIZE = isize(DIRN); AL_SIZE = isize("java.util.ArrayList")
# ---- insiemi freddi ----
L2 = {}   # oid -> (size, kind, q)   kind: inf, name, blocks, dir, dirname, al, alarr
for oid, (par, q) in inodefile.items():
    if par in hot_dir: continue
    L2[oid] = (INF_SIZE, "INodeFile", q)
    _, rf = ref_fields(q); r = dict(rf)
    if r["name"] in bytearr: L2[r["name"]] = (a8(16 + bytearr[r["name"]][1]), "nome", None)
    if r["blocks"] in objarr: L2[r["blocks"]] = (a8(16 + 8 * objarr[r["blocks"]][1]), "BlockInfo[]", objarr[r["blocks"]][0])
EXT = {}  # L3 = L2 + EXT
al_q = {}
want_al = {dirs[k][1] for k in cold_date_dirs if dirs[k][1]}
def h_al(st, q):
    if st == 0x21:
        oid = U8.unpack_from(mm, q)[0]
        if oid in want_al: al_q[oid] = q
walk(h_al)
for k in cold_date_dirs:
    nid, ch, q = dirs[k]
    EXT[k] = (DIR_SIZE, "INodeDirectory", q)
    EXT[nid] = (a8(16 + bytearr[nid][1]), "nome cartella", None)
    if ch in al_q:
        EXT[ch] = (AL_SIZE, "ArrayList", al_q[ch])
        _, rf = ref_fields(al_q[ch]); ed = dict(rf)["elementData"]
        if ed in objarr: EXT[ed] = (a8(16 + 8 * objarr[ed][1]), "Object[] figli", objarr[ed][0])

def refs_of(oid, kind, q):
    """[(etichetta campo, bersaglio)] per un oggetto freddo."""
    if q is None: return []
    if kind in ("BlockInfo[]", "Object[] figli"):
        n = U4.unpack_from(mm, q + 12)[0]
        return [(kind + "[i]", U8.unpack_from(mm, q + 24 + 8 * i)[0]) for i in range(n)]
    cid, rf = ref_fields(q)
    return [(cls_name[cid].split(".")[-1] + "." + fn, v) for fn, v in rf]

class Union:
    def __init__(self, *ds): self.ds = ds
    def __contains__(self, k): return any(k in x for x in self.ds)
    def __getitem__(self, k):
        for x in self.ds:
            if k in x: return x[k]
        raise KeyError(k)
    def keys(self): return [k for x in self.ds for k in x]
    def values(self): return [v for x in self.ds for v in x.values()]
    def __len__(self): return sum(len(x) for x in self.ds)

def analyze(cold, label):
    order = sorted(cold.keys())  # in fila per indirizzo, come cold.bin
    fields_out = Counter(); fields_in = Counter(); nulls = 0
    per_page = []; cur = set(); used = 0; page_no = 0
    targets = set(); edges = 0
    dump = open(os.environ["DUMP"] + "." + label, "w") if os.environ.get("DUMP") else None
    for oid in order:
        size, kind, q = cold[oid]
        if dump: dump.write("O %d %d\n" % (oid, size))
        if used + size > PAGE:
            per_page.append(len(cur)); cur = set(); used = 0
        used += size
        for fl, v in refs_of(oid, kind, q):
            if v == 0: nulls += 1; continue
            if v in cold: fields_in[fl] += 1; continue
            fields_out[fl] += 1; edges += 1; targets.add(v); cur.add(v)
            if dump: dump.write("R %d\n" % v)
    per_page.append(len(cur))
    if dump: dump.close()
    cold_bytes = sum(v[0] for v in cold.values())
    return dict(label=label, cold_objects=len(cold), cold_bytes=cold_bytes, cold_pages=len(per_page),
                out_refs=edges, out_refs_by_field=dict(fields_out.most_common()),
                in_cold_refs_by_field=dict(fields_in.most_common()), null_refs=nulls,
                per_page_unique_sum=sum(per_page), global_unique_targets=len(targets)), targets

res = {"histo_INodeFile_size": INF_SIZE, "hot_dirs": len(hot_dir), "cold_date_dirs": len(cold_date_dirs),
       "pages_with_objects": len(pages_all), "page_bytes": PAGE}
tsets = {}
del inodefile
for label, cold in (("L2", Union(L2)), ("L3", Union(L2, EXT))):
    r, t = analyze(cold, label); res[label] = r; tsets[label] = t
    print(json.dumps(r, indent=1), flush=True)

# ---- passata 2: classe e pagina vera dei bersagli ----
allt = tsets["L2"] | tsets["L3"]
tcls = {}
def h2(st, q):
    oid = U8.unpack_from(mm, q)[0]
    if oid in allt:
        if st == 0x21: tcls[oid] = cls_name[U8.unpack_from(mm, q + 12)[0]]
        elif st == 0x22: tcls[oid] = cls_name.get(U8.unpack_from(mm, q + 16)[0], "?[]")
        else: tcls[oid] = "array primitivo"
walk(h2)
for label in ("L2", "L3"):
    t = tsets[label]
    byc = Counter(tcls.get(x, "non trovato") for x in t)
    tpages = {x >> PAGE_SHIFT for x in t}
    # pagine dell'heap che contengono un bersaglio, escluse quelle che contengono solo freddi del set
    res[label]["targets_by_class"] = dict(byc.most_common(15))
    res[label]["heap_pages_with_target"] = len(tpages)
    res[label]["heap_pages_with_target_share"] = len(tpages) / len(pages_all)
json.dump(res, open(outp, "w"), indent=1)
print(json.dumps({k: res[k] for k in ("L2", "L3")}, indent=1))
