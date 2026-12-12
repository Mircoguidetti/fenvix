"""Compressione lz4 per pagina da 4 KB (come zram, ma in Python): secondo metodo indipendente.
Uso: python3 -I lz4pages.py <file> [file_pagine_presenti|-] [uscita_dimensioni.npy]
Pagine tutte a zero: zram le salva senza spazio, qui contano 0."""
import sys, lz4.block, array
f = open(sys.argv[1], "rb"); pres = open(sys.argv[2], "rb").read() if len(sys.argv) > 2 and sys.argv[2] != "-" else None
sizes = array.array("i")
orig = comp = zero = n = 0; i = 0
while True:
    b = f.read(4096)
    if not b: break
    if pres is not None and not pres[i]: i += 1; continue
    i += 1; n += 1; orig += len(b)
    if b.count(0) == len(b): zero += 1; sizes.append(0); continue
    c = len(lz4.block.compress(b, store_size=False))
    comp += min(c, 4096); sizes.append(min(c, 4096))
print(f"LZ4 paginaMB={orig/2**20:.1f} compressoMB={comp/2**20:.1f} rapporto={orig/max(comp,1):.3f} pagine={n} pagine_zero={zero}")
if len(sys.argv) > 3:
    import numpy as np; np.save(sys.argv[3], np.array(sizes, dtype=np.int32))
