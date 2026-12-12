#!/usr/bin/env python3
"""Caso Yahoo (8 milioni di file, 30% caldi): % di DRAM liberata con la compressione per oggetti.
Cosa si conta (stessa configurazione da entrambi i lati, RSS misurata):
  file freddi  (cold.bin, 1.069.342.856 B): restano in RAM  bytes / rapporto_per_oggetti * spesa
  cartelle fredde (cold_ext - cold): restano in RAM  bytes / rapporto zstd3 64KB (misurato su cold_ext) * spesa
  spesa = mem_used/compr di zram lz4 misurato sugli stessi byte (+1,9%), tenuta anche se la compressione la fa il prodotto
  mappe del GC (STIMA dal codice di ZGC 21, NON misurata): remembered set 2 bit ogni 8 B = 3,125% delle pagine fredde
  %  = liberati / RSS media misurata
Uso: calc_obj.py <objcomp.json>"""
import os
import json, statistics as st, sys
G = (os.environ.get("RES") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "risultati"))
o = json.load(open(sys.argv[1])); ce = json.load(open(f"{G}/S8_snapshot/cold_ext.bin.compress.json"))
c = json.load(open(f"{G}/S8_snapshot/cold.bin.compress.json"))
ovh = c["zram_lz4_mem_used"] / c["zram_lz4_compr"]
files = o["bytes"]; dirs = ce["bytes"] - files
keep = files / o["per_oggetti_ratio"] * ovh + dirs / ce["zstd3_64k_ratio"] * ovh
freed = ce["bytes"] - keep; remset = ce["bytes"] * 2 / 64
for cfg in ("D0_8M_base", "D6_8M_soft5000_arena2"):
    rows = [l.split() for l in open(f"{G}/{cfg}/rss.txt") if len(l.split()) == 5]
    R = st.mean(int(r[1]) for r in rows) * 1024
    print(f"{cfg}: RSS {R/1e6:.0f} MB | per oggetti K={o['K']} L={o['livello']} rapporto {o['per_oggetti_ratio']} -> "
          f"liberati {freed/1e6:.0f} MB = {freed/R*100:.1f}% | + remembered set (stima) {(freed+remset)/R*100:.1f}%")
