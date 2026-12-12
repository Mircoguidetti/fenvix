#!/usr/bin/env python3
"""Compressione dei dati freddi (cold.bin) in piu' modi.
 1. lz4 per pagina da 4 KB (come zram lz4)                      -> confrontato con zram vero (zcomp)
 2. zstd per pagina da 4 KB, livelli 1 e 3 (zram zstd, comune nei kernel delle distro; non su questa macchina)
 3. zstd a blocchi da 64 KB, livello 3 (compressione fatta dal prodotto stesso, non da zram)
Pagine incomprimibili: si conta la pagina intera (come zram).
Uso: compress_measure.py <cold.bin> [zram_dev]"""
import json, subprocess, sys, lz4.block, zstandard as zs
path = sys.argv[1]; dev = sys.argv[2] if len(sys.argv) > 2 else None
data = open(path, "rb").read(); n = len(data); P = 4096
def per_chunk(fn, C):
    t = 0
    for i in range(0, n, C):
        c = data[i:i + C]; t += min(len(fn(c)), len(c))
    return t
res = {"bytes": n}
res["lz4_4k"] = per_chunk(lambda c: lz4.block.compress(c, store_size=False), P)
for lvl in (1, 3):
    cz = zs.ZstdCompressor(level=lvl)
    res["zstd%d_4k" % lvl] = per_chunk(cz.compress, P)
cz = zs.ZstdCompressor(level=3)
res["zstd3_64k"] = per_chunk(cz.compress, 65536)
# 4. zstd per pagina 4 KB con dizionario (zram lo supporta: algorithm_params "algo=zstd dict=..." in docs.kernel.org zram.html; versione del kernel non indicata).
#    Dizionario 110 KB addestrato SOLO sulla prima meta' delle pagine; misura SOLO sulla seconda meta' (dati mai visti).
pages = [data[i:i + P] for i in range(0, n - n % P, P)]
half = len(pages) // 2
d = zs.train_dictionary(112640, pages[:half][::max(1, half // 20000)])
cd = zs.ZstdCompressor(level=3, dict_data=d)
tail = pages[half:]; tb = sum(len(c) for c in tail)
res["zstd3_4k_dict_secondhalf_bytes"] = tb
res["zstd3_4k_dict_secondhalf"] = sum(min(len(cd.compress(c)), P) for c in tail)
cz3 = zs.ZstdCompressor(level=3)
res["zstd3_4k_nodict_secondhalf"] = sum(min(len(cz3.compress(c)), P) for c in tail)
if dev is not None:
    out = subprocess.run([__import__("os").path.dirname(__import__("os").path.abspath(__file__)) + "/zcomp", path, dev], capture_output=True, text=True).stdout
    kv = dict(x.split("=") for x in out.split())
    res["zram_lz4_mem_used"] = int(kv["mem_used_delta"]); res["zram_lz4_compr"] = int(kv["compr_delta"])
for k, v in list(res.items()):
    if k.endswith("_secondhalf"): res[k + "_ratio"] = round(res["zstd3_4k_dict_secondhalf_bytes"] / v, 3)
    elif k != "bytes" and not k.endswith("_bytes"): res[k + "_ratio"] = round(n / v, 3)
print(json.dumps(res, indent=1))
json.dump(res, open(path + ".compress.json", "w"), indent=1)
