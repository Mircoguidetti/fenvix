#!/usr/bin/env python3
"""Caso Yahoo (8M file, 30% caldi), D6: % di RAM liberata con la compressione per oggetti, byte freddi SENZA doppioni.
Stessa formula di lab/exp2b-namenode-20/script/calc_obj.py:
  file freddi (L2 senza doppioni, meno i nomi usati anche da file caldi): restano in RAM byte/rapporto_per_oggetti*spesa
  cartelle fredde (51.968.000 B): restano in RAM byte/rapporto zstd3 64KB*spesa
  spesa = zram lz4 mem_used/compr misurato (+1,7%)
  remembered set (STIMA dal codice di ZGC): 2 bit ogni 8 B = 3,125% dei byte freddi L3
  lista dei riferimenti uscenti ordinata (list_size.py): 8.420.361 B, sottratti
Uso: calc_obj_dedup.py"""
import json, os, statistics as st
R0 = os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."); RES = os.path.join(R0, "..", "exp2b-namenode-20", "risultati")
rows = [l.split() for l in open(f"{RES}/D6_8M_soft5000_arena2/rss.txt") if len(l.split()) == 5]
RSS = st.mean(int(r[1]) for r in rows) * 1024
c = json.load(open(f"{RES}/S8_snapshot/cold.bin.compress.json")); ce = json.load(open(f"{RES}/S8_snapshot/cold_ext.bin.compress.json"))
ns = json.load(open(f"{R0}/risultati/names_shared_8M.json")); ls = json.load(open(f"{R0}/risultati/list_size_L3.json"))
ovh = c["zram_lz4_mem_used"] / c["zram_lz4_compr"]; dirs = ce["bytes"] - c["bytes"]
print(f"RSS D6 {RSS/1e6:.1f} MB, soglia {0.2*RSS/1e6:.1f} MB")
for K, L in ((4096, 19), (4096, 3), (1024, 19), (1024, 3)):
    o = json.load(open(f"{R0}/risultati/oc_dedup_K{K}_L{L}.json"))
    files = o["bytes"] - ns["bytes_names_used_by_cold_and_hot"]
    keep = o["per_oggetti"] * ovh + dirs / ce["zstd3_64k_ratio"] * ovh
    freed = files + dirs - keep; remset = (files + dirs) * 2 / 64; lst = ls["bytes_varint"]
    a = freed - lst; b = a + remset
    print(f"K={K} L={L} rapporto {o['per_oggetti_ratio']}: liberati {freed/1e6:.1f} MB = {freed/RSS*100:.2f}% | "
          f"con lista {a/1e6:.1f} MB = {a/RSS*100:.2f}% (margine {(a-0.2*RSS)/1e6:+.1f} MB) | "
          f"+ remembered set (stima) {b/RSS*100:.2f}% (margine {(b-0.2*RSS)/1e6:+.1f} MB)")
