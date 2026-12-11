#!/usr/bin/env python3
"""Analisi oggetto per oggetto dell'heap della NameNode (esperimento 2b).

Freddi = per ogni INodeFile il cui genitore NON e' una cartella calda (dt=2026-11-19 o dt=2026-11-20):
         l'oggetto INodeFile, il suo nome (byte[]) e il suo array blocks (BlockInfo[]).
I byte veri di ogni oggetto freddo vengono presi dalla copia della memoria (heap.mem), messi in fila
in ordine di indirizzo (come farebbe il prodotto) e scritti in cold.bin.
Dimensioni in memoria: INodeFile dall'istogramma jcmd; array = align8(16 + n*elem).
Uso: analyze_hprof.py <snapdir>
"""
import bisect, json, mmap, re, struct, sys
d = sys.argv[1]
HOTD = int(__import__("os").environ.get("HOTD", "2"))  # ultime HOTD date su 20 = calde
HOT_DIRS = {("dt=2026-11-%02d" % d).encode() for d in range(21 - HOTD, 21)}

def a8(x): return (x + 7) & ~7

# istogramma: dimensione esatta di INodeFile e totale heap vivo
histo = {}
total_live = 0
for l in open(d + "/histo.txt"):
    m = re.match(r"\s*\d+:\s+(\d+)\s+(\d+)\s+(\S+)", l)
    if m:
        histo[m.group(3)] = (int(m.group(1)), int(m.group(2)))
    m2 = re.match(r"Total\s+(\d+)\s+(\d+)", l.strip())
    if m2: total_live = int(m2.group(2))
INF = "org.apache.hadoop.hdfs.server.namenode.INodeFile"
INF_SIZE = histo[INF][1] // histo[INF][0]

f = open(d + "/heap.hprof", "rb"); mm = mmap.mmap(f.fileno(), 0, access=mmap.ACCESS_READ)
p = mm.find(b"\0") + 1
idsz = struct.unpack_from(">I", mm, p)[0]; assert idsz == 8; p += 4 + 8
U4, U8 = struct.Struct(">I"), struct.Struct(">Q")
TS = {2: 8, 4: 1, 5: 2, 6: 4, 7: 8, 8: 1, 9: 2, 10: 4, 11: 8}
strings = {}; cls_name = {}   # class obj id -> name
cls_super = {}; cls_fields = {}
inodefile = {}   # id -> (name_id, parent_id, blocks_id)
dirs = {}        # id -> name_id
dirch = {}       # id -> children (ArrayList) id
bytearr = {}     # id -> (off_in_hprof, n)
barr = {}        # BlockInfo[] id -> n
n_sub = 0
want = {}
def field_layout(cid):
    out = []
    while cid:
        out += cls_fields.get(cid, []); cid = cls_super.get(cid, 0)
    return out
end = len(mm)
INF_C = DIR_C = BIA_C = None
INF_L = DIR_L = None
while p < end:
    tag = mm[p]; ln = U4.unpack_from(mm, p + 5)[0]; body = p + 9; p = body + ln
    if tag == 0x01:
        strings[U8.unpack_from(mm, body)[0]] = mm[body + 8: body + ln]
    elif tag == 0x02:
        cid = U8.unpack_from(mm, body + 4)[0]; nid = U8.unpack_from(mm, body + 16)[0]
        nm = strings[nid].decode().replace("/", ".")
        cls_name[cid] = nm
        if nm == INF: INF_C = cid
        elif nm == "org.apache.hadoop.hdfs.server.namenode.INodeDirectory": DIR_C = cid
        elif nm == "[Lorg.apache.hadoop.hdfs.server.blockmanagement.BlockInfo;": BIA_C = cid
    elif tag in (0x0C, 0x1C):
        q = body; e = body + ln
        while q < e:
            st = mm[q]; q += 1; n_sub += 1
            if st == 0x21:
                oid = U8.unpack_from(mm, q)[0]; cid = U8.unpack_from(mm, q + 12)[0]; nb = U4.unpack_from(mm, q + 20)[0]
                v = q + 24
                if cid == INF_C or cid == DIR_C:
                    if INF_L is None and cid == INF_C: INF_L = field_layout(INF_C)
                    if DIR_L is None and cid == DIR_C: DIR_L = field_layout(DIR_C)
                    lay = INF_L if cid == INF_C else DIR_L
                    vals = {}; o = v
                    for (fname, t) in lay:
                        sz = TS[t]
                        if t == 2: vals[fname] = U8.unpack_from(mm, o)[0]
                        o += sz
                    if cid == INF_C: inodefile[oid] = (vals[b"name"], vals[b"parent"], vals[b"blocks"])
                    else: dirs[oid] = vals[b"name"]; dirch[oid] = vals.get(b"children", 0)
                q = v + nb
            elif st == 0x23:
                oid = U8.unpack_from(mm, q)[0]; n = U4.unpack_from(mm, q + 12)[0]; t = mm[q + 16]
                if t == 8: bytearr[oid] = (q + 17, n)
                q += 17 + n * TS[t]
            elif st == 0x22:
                oid = U8.unpack_from(mm, q)[0]; n = U4.unpack_from(mm, q + 12)[0]; cid = U8.unpack_from(mm, q + 16)[0]
                if cid == BIA_C: barr[oid] = n
                q += 24 + n * 8
            elif st == 0x20:
                cid = U8.unpack_from(mm, q)[0]; sup = U8.unpack_from(mm, q + 12)[0]
                cls_super[cid] = sup
                o = q + 8 + 4 + 8 * 6 + 4
                ncp = struct.unpack_from(">H", mm, o)[0]; o += 2
                for _ in range(ncp):
                    t = mm[o + 2]; o += 3 + TS[t]
                nst = struct.unpack_from(">H", mm, o)[0]; o += 2
                for _ in range(nst):
                    t = mm[o + 8]; o += 9 + TS[t]
                nf = struct.unpack_from(">H", mm, o)[0]; o += 2
                fl = []
                for _ in range(nf):
                    nid = U8.unpack_from(mm, o)[0]; t = mm[o + 8]; o += 9
                    fl.append((strings[nid], t))
                cls_fields[cid] = fl
                q = o
            elif st == 0xFF or st == 0x05 or st == 0x07: q += 8
            elif st == 0x01: q += 16
            elif st in (0x02, 0x03, 0x08): q += 16
            elif st in (0x04, 0x06): q += 12
            else: raise SystemExit("subrecord sconosciuto 0x%x" % st)

def bname(bid):
    o, n = bytearr[bid]; return mm[o:o + n]
hot_dir_ids = {did for did, nid in dirs.items() if nid in bytearr and bname(nid) in HOT_DIRS}

# memoria vera
meta = json.load(open(d + "/heap.mem.json")); starts = [m[0] for m in meta]
hm = open(d + "/heap.mem", "rb"); mem = mmap.mmap(hm.fileno(), 0, access=mmap.ACCESS_READ)
def memoff(addr):
    i = bisect.bisect_right(starts, addr) - 1
    if i < 0: return None
    a, b, off = meta[i]
    return off + (addr - a) if addr < b else None

cold = []   # (addr, size, kind)
nhot = ncold = 0
for oid, (nid, par, bid) in inodefile.items():
    if par in hot_dir_ids: nhot += 1; continue
    ncold += 1
    cold.append((oid, INF_SIZE, 0))
    if nid in bytearr: cold.append((nid, a8(16 + bytearr[nid][1]), 1))
    if bid in barr: cold.append((bid, a8(16 + 8 * barr[bid]), 2))

# --- estensione: cartelle data fredde (dt= non calde) con nome, ArrayList dei figli e suo Object[] ---
ALC = [c for c, nm in cls_name.items() if nm == "java.util.ArrayList"][0]
AL_L = field_layout(ALC)
cold_dir_ids = [did for did, nid in dirs.items() if nid in bytearr and bname(nid).startswith(b"dt=") and did not in hot_dir_ids]
want_al = {dirch[did] for did in cold_dir_ids if dirch.get(did)}
al_elem = {}; want_arr = {}
def scan(handler):
    q0 = mm.find(b"\0") + 1 + 4 + 8; pp = q0
    while pp < end:
        tag = mm[pp]; ln = U4.unpack_from(mm, pp + 5)[0]; body = pp + 9; pp = body + ln
        if tag not in (0x0C, 0x1C): continue
        q = body; e = body + ln
        while q < e:
            st = mm[q]; q += 1
            if st == 0x21:
                nb = U4.unpack_from(mm, q + 20)[0]; handler(st, q); q += 24 + nb
            elif st == 0x23:
                n = U4.unpack_from(mm, q + 12)[0]; t = mm[q + 16]; q += 17 + n * TS[t]
            elif st == 0x22:
                n = U4.unpack_from(mm, q + 12)[0]; handler(st, q); q += 24 + n * 8
            elif st == 0x20:
                o = q + 8 + 4 + 8 * 6 + 4
                ncp = struct.unpack_from(">H", mm, o)[0]; o += 2
                for _ in range(ncp): t = mm[o + 2]; o += 3 + TS[t]
                nst = struct.unpack_from(">H", mm, o)[0]; o += 2
                for _ in range(nst): t = mm[o + 8]; o += 9 + TS[t]
                nf = struct.unpack_from(">H", mm, o)[0]; o += 2 + 9 * nf
                q = o
            elif st in (0xFF, 0x05, 0x07): q += 8
            elif st in (0x01, 0x02, 0x03, 0x08): q += 16
            elif st in (0x04, 0x06): q += 12
def h_al(st, q):
    if st != 0x21: return
    oid = U8.unpack_from(mm, q)[0]
    if oid in want_al:
        o = q + 24
        for (fname, t) in AL_L:
            if fname == b"elementData": al_elem[oid] = U8.unpack_from(mm, o)[0]
            o += TS[t]
scan(h_al)
want_arr = set(al_elem.values())
arr_len = {}
def h_arr(st, q):
    if st != 0x22: return
    oid = U8.unpack_from(mm, q)[0]
    if oid in want_arr: arr_len[oid] = U4.unpack_from(mm, q + 12)[0]
scan(h_arr)
DIR_SIZE = histo["org.apache.hadoop.hdfs.server.namenode.INodeDirectory"][1] // histo["org.apache.hadoop.hdfs.server.namenode.INodeDirectory"][0]
AL_SIZE = histo["java.util.ArrayList"][1] // histo["java.util.ArrayList"][0]
ext_list = []
for did in cold_dir_ids:
    ext_list.append((did, DIR_SIZE, 3))
    nid = dirs[did]; ext_list.append((nid, a8(16 + bytearr[nid][1]), 4))
    al = dirch.get(did)
    if al:
        ext_list.append((al, AL_SIZE, 5))
        ea = al_elem.get(al)
        if ea in arr_len: ext_list.append((ea, a8(16 + 8 * arr_len[ea]), 6))
cold.sort()
# controllo coerenza: klass word uguale per tutti gli INodeFile; lunghezza degli array uguale all'hprof
kw = {}; bad = 0; out_of = 0
w = open(d + "/cold.bin", "wb")
by_kind = [0, 0, 0]
for addr, size, kind in cold:
    o = memoff(addr)
    if o is None or memoff(addr + size - 1) is None: out_of += 1; continue
    obj = mem[o:o + size]
    if kind == 0:
        k = obj[8:12]; kw[k] = kw.get(k, 0) + 1
    else:
        n = struct.unpack_from("<I", obj, 12)[0]
        expn = bytearr[addr][1] if kind == 1 else barr[addr]
        if n != expn: bad += 1
    by_kind[kind] += size
    w.write(obj)
w.close()
allc = sorted(cold + ext_list); ext_bytes = 0
w2 = open(d + "/cold_ext.bin", "wb")
for addr, size, kind in allc:
    o = memoff(addr)
    if o is None or memoff(addr + size - 1) is None: continue
    if kind >= 3: ext_bytes += size
    w2.write(mem[o:o + size])
w2.close()
top_kw = max(kw.values()) if kw else 0
res = dict(total_live_bytes=total_live, inodefile_size=INF_SIZE, inodefiles=len(inodefile), dirs=len(dirs),
           hot_files=nhot, cold_files=ncold, cold_objects=len(cold), cold_bytes=sum(by_kind),
           cold_inodefile=by_kind[0], cold_names=by_kind[1], cold_blockarrays=by_kind[2],
           inodefile_klass_consistent=top_kw, inodefile_klass_other=sum(kw.values()) - top_kw,
           array_len_mismatch=bad, cold_dirs=len(cold_dir_ids), ext_dir_bytes=ext_bytes, ext_arraylists_found=len(al_elem), ext_arrays_found=len(arr_len), outside_copy=out_of, hprof_subrecords=n_sub)
json.dump(res, open(d + "/analysis.json", "w"), indent=1)
print(json.dumps(res, indent=1))
