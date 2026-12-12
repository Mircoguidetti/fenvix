#!/usr/bin/env python3
"""Caso Yahoo (8M file, 30% caldi), configurazione D6: RAM liberata meno il costo della lista dei riferimenti uscenti.
Cosa si conta:
  RSS = media misurata di D6 (lab/exp2b-namenode-20/risultati/D6_8M_soft5000_arena2/rss.txt, colonna 2 in kB)
  disco: liberati = byte freddi L3 (1:1, come pageout_disk.sh: 716.888 kB su 717.000 kB)
  per oggetti: come lab/exp2b-namenode-20/script/calc_obj.py (rapporto 19,043, spesa zram 1,7%)
  "vecchio" = byte freddi contati per file (nomi condivisi contati piu' volte: analyze_hprof.py)
  "corretto" = byte freddi distinti (outrefs.py L3) meno i nomi usati anche da file caldi (names_shared.py)
  per oggetti corretto: STIMA, il rapporto 19,043 non e' rimisurato sui byte senza doppioni
  lista: 0 / varint (1,0 byte per voce) / 4 byte / 8 byte per voce (list_size.py)
Uso: calc_margine.py   (dalla radice del repo o da qualunque cartella)"""
import json, os, statistics as st
R0 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RES = os.path.join(R0, "..", "exp2b-namenode-20", "risultati")
rows = [l.split() for l in open(f"{RES}/D6_8M_soft5000_arena2/rss.txt") if len(l.split()) == 5]
RSS = st.mean(int(r[1]) for r in rows) * 1024
c = json.load(open(f"{RES}/S8_snapshot/cold.bin.compress.json")); ce = json.load(open(f"{RES}/S8_snapshot/cold_ext.bin.compress.json"))
o = json.load(open(f"{RES}/S8_snapshot/objcomp_K4096_L19.json"))
m = json.load(open(f"{R0}/risultati/outrefs_8M.json")); ns = json.load(open(f"{R0}/risultati/names_shared_8M.json"))
ls = json.load(open(f"{R0}/risultati/list_size_L3.json"))
ovh = c["zram_lz4_mem_used"] / c["zram_lz4_compr"]
dirs = ce["bytes"] - c["bytes"]                     # cartelle fredde (51.968.000), senza doppioni
def obj_freed(files): return files + dirs - (files / o["per_oggetti_ratio"] * ovh + dirs / ce["zstd3_64k_ratio"] * ovh)
files_new = m["L2"]["cold_bytes"] - ns["bytes_names_used_by_cold_and_hot"]
cases = {"disco vecchio": ce["bytes"], "disco corretto": m["L3"]["cold_bytes"] - ns["bytes_names_used_by_cold_and_hot"],
         "per oggetti vecchio": obj_freed(c["bytes"]), "per oggetti corretto (stima)": obj_freed(files_new)}
lists = {"senza lista": 0, "lista varint": ls["bytes_varint"], "lista 4 B": ls["bytes_4"], "lista 8 B": ls["bytes_8"]}
print(f"RSS D6 {RSS/1e6:.1f} MB, soglia 20% = {RSS*0.2/1e6:.1f} MB")
out = {}
for k, fr in cases.items():
    for lk, lb in lists.items():
        net = fr - lb; out[f"{k} | {lk}"] = net
        print(f"{k:30s} {lk:12s} liberati {net/1e6:8.1f} MB = {net/RSS*100:5.2f}%  margine {(net-0.2*RSS)/1e6:+7.1f} MB")
