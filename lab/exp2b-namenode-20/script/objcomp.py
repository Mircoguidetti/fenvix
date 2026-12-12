#!/usr/bin/env python3
"""Compressione "che conosce gli oggetti" sui byte freddi veri (cold.bin = INodeFile + nome byte[] + BlockInfo[],
in ordine di indirizzo, come escono dall'heap). Il prodotto la farebbe sulle pagine fredde chiuse.
Per ogni blocco di K oggetti consecutivi (accesso: si decomprime il blocco intero):
  - INodeFile (96 B): 12 colonne da 8 B; ogni colonna in differenze con l'oggetto precedente (int64), poi zstd
  - nome byte[]: intestazioni (16 B) in un flusso, testi in un altro, poi zstd
  - BlockInfo[]: intestazioni in un flusso, riferimenti (8 B) in differenze, poi zstd
Confronto sullo stesso blocco: zstd 3 sui byte grezzi. Il tipo di oggetto si riconosce dalla klass (offset 8, 4 B):
alla prima apparizione di una klass si decide il tipo guardando la forma dell'oggetto, poi si usa la tabella.
Verifiche: la somma delle dimensioni degli oggetti = lunghezza del file; ogni blocco viene decompresso e
ricostruito (differenze annullate, oggetti rimessi nell'ordine originale) e confrontato byte per byte con l'originale.
Si conta anche il flusso dei tipi (1 byte per oggetto, compresso), che serve per ricostruire l'ordine.
Uso: objcomp.py <cold.bin> <K> [livello_zstd]"""
import json, struct, sys, numpy as np, zstandard as zs
path, K = sys.argv[1], int(sys.argv[2]); LV = int(sys.argv[3]) if len(sys.argv) > 3 else 19
data = memoryview(open(path, "rb").read()); n = len(data)
a8 = lambda x: (x + 7) // 8 * 8
kind = {}  # klass -> 'F' | 'B' (byte[]) | 'A' (BlockInfo[])
def classify(off):
    ln = struct.unpack_from("<i", data, off + 12)[0]
    # i nomi hanno almeno 5 caratteri; un BlockInfo[] da 1 elemento puo' iniziare con un byte stampabile
    if 4 < ln < 400 and off + 16 + ln <= n and all(32 <= c < 127 for c in bytes(data[off + 16: off + 16 + ln])): return "B"
    if ln in (1, 2, 3) and struct.unpack_from("<Q", data, off + 16)[0] != 0: return "A"
    return "F"
czL = zs.ZstdCompressor(level=LV); cz3 = zs.ZstdCompressor(level=3)
def delta64(b):
    a = np.frombuffer(b, dtype="<i8")
    if a.size == 0: return b""
    d = np.empty_like(a); d[0] = a[0]; d[1:] = a[1:] - a[:-1]; return d.tobytes()
tot_raw = tot_obj = tot_plain = 0; off = 0; nobj = 0; nblk = 0; cnt = {"F": 0, "B": 0, "A": 0}
while off < n:
    F, BH, BT, AH, AR = [], [], [], [], []; start = off; seq = bytearray()
    for _ in range(K):
        if off >= n: break
        kl = struct.unpack_from("<I", data, off + 8)[0]
        if kl not in kind: kind[kl] = classify(off)
        t = kind[kl]; cnt[t] += 1; seq.append(ord(t))
        if t == "F": F.append(bytes(data[off:off + 96])); off += 96
        elif t == "B":
            ln = struct.unpack_from("<i", data, off + 12)[0]; sz = a8(16 + ln)
            BH.append(bytes(data[off:off + 16])); BT.append(bytes(data[off + 16:off + sz])); off += sz
        else:
            ln = struct.unpack_from("<i", data, off + 12)[0]; sz = a8(16 + 8 * ln)
            AH.append(bytes(data[off:off + 16])); AR.append(bytes(data[off + 16:off + sz])); off += sz
        nobj += 1
    raw = bytes(data[start:off]); tot_raw += len(raw); tot_plain += len(cz3.compress(raw))
    cols = b""
    if F:
        m = np.frombuffer(b"".join(F), dtype="<i8").reshape(len(F), 12)
        cols = b"".join(delta64(np.ascontiguousarray(m[:, j]).tobytes()) for j in range(12))
    streams = [cols, b"".join(BH), b"".join(BT), b"".join(AH), delta64(b"".join(AR)), bytes(seq)]
    comp = [czL.compress(s) for s in streams]
    tot_obj += sum(len(c) for c in comp) + 8 * len(streams)  # +8 B di lunghezza per flusso
    # --- ricostruzione dai soli flussi compressi ---
    dz = zs.ZstdDecompressor(); u = [dz.decompress(c) if len(c) else b"" for c in comp]
    und = lambda b: np.cumsum(np.frombuffer(b, dtype="<i8"), dtype="<i8").tobytes() if b else b""
    sq = u[5]; nF = sq.count(b"F")
    if nF:
        colsu = u[0]; L = 8 * nF
        m = np.empty((nF, 12), dtype="<i8")
        for j in range(12): m[:, j] = np.frombuffer(und(colsu[j * L:(j + 1) * L]), dtype="<i8")
        Fb = m.tobytes()
    bh, bt, ah, ar = u[1], u[2], u[3], und(u[4]); out = bytearray(); iF = iB = iA = pt = pr = 0
    for t in sq:
        if t == 70: out += Fb[iF * 96:(iF + 1) * 96]; iF += 1
        elif t == 66:
            h = bh[iB * 16:(iB + 1) * 16]; ln = struct.unpack_from("<i", h, 12)[0]; sz = a8(16 + ln) - 16
            out += h + bt[pt:pt + sz]; pt += sz; iB += 1
        else:
            h = ah[iA * 16:(iA + 1) * 16]; ln = struct.unpack_from("<i", h, 12)[0]; sz = 8 * ln
            out += h + ar[pr:pr + sz]; pr += sz; iA += 1
    assert bytes(out) == raw, "ricostruzione diversa a offset %d" % start
    nblk += 1
assert tot_raw == n, (tot_raw, n)
res = dict(blocchi_ricostruiti_identici=nblk, file=path, bytes=n, K=K, livello=LV, oggetti=nobj, per_tipo=cnt, klass={hex(k): v for k, v in kind.items()},
           zstd3_blocco_grezzo=tot_plain, zstd3_blocco_grezzo_ratio=round(n / tot_plain, 3),
           per_oggetti=tot_obj, per_oggetti_ratio=round(n / tot_obj, 3), blocco_medio_KB=round(n / max(1, -(-nobj // K)) / 1024, 1))
print(json.dumps(res, indent=1))
