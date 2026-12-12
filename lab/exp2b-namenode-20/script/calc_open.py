#!/usr/bin/env python3
"""Freddi "chiusi" e "aperti" nella NameNode (disegno R3: si comprimono solo le pagine chiuse).
Riferimenti uscenti per tipo (codice Hadoop 3.5.0):
  nome byte[]      : nessun riferimento                                  -> CHIUSO sempre
  INodeFile        : parent (cartella dt= fredda), name (freddo), blocks (freddo),
                     features = EMPTY_FEATURE (array statico condiviso, INodeWithAdditionalFields.java:123-124),
                     next (catena della tabella INodeMap, INodeWithAdditionalFields.java:121, INode qualsiasi)
                                                                         -> APERTO (2 riferimenti da gestire)
  BlockInfo[]      : punta ai BlockInfo, caldi (riscritti dal block report) -> APERTO
  cartelle dt=     : parent = cartella della tabella (calda)            -> APERTO
Livelli: L1 solo chiusi stretti (nomi); L2 + INodeFile (se EMPTY_FEATURE e next sono gestiti); L3 tutto (se i
bersagli caldi non si spostano o lo spostamento viene corretto senza toccare la pagina fredda).
% = byte liberati / RSS media misurata (config regolata C6 a 4M, D6 a 8M). Liberati: disco = tutti i byte;
compressione = byte * (1 - spesa / rapporto), rapporto zstd3 64KB misurato su cold_ext (stesso per tutte le parti,
approssimazione: i nomi da soli non sono stati misurati a parte)."""
import os
import json, statistics as st
G = (os.environ.get("RES") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "risultati"))
def rss(c):
    rows = [l.split() for l in open(f"{G}/{c}/rss.txt") if len(l.split()) == 5]
    return st.mean(int(r[1]) for r in rows) * 1024
for snap, cfg, nome in (("S0_snapshot", "C6_soft2500_arena2", "4M file, 10% caldi"),
                        ("S8_snapshot", "D6_8M_soft5000_arena2", "8M file, 30% caldi (Yahoo)")):
    a = json.load(open(f"{G}/{snap}/analysis.json")); ce = json.load(open(f"{G}/{snap}/cold_ext.bin.compress.json"))
    ovh = ce["zram_lz4_mem_used"] / ce["zram_lz4_compr"]; r = ce["zstd3_64k_ratio"]; R = rss(cfg)
    L1 = a["cold_names"]; L2 = L1 + a["cold_inodefile"]; L3 = L2 + a["cold_blockarrays"] + a["ext_dir_bytes"]
    assert L3 == a["cold_bytes"] + a["ext_dir_bytes"]
    print(f"{nome} | RSS {R/1e6:.0f} MB | rapporto zstd64K {r}")
    for lv, b in (("L1 solo nomi (chiusi stretti)", L1), ("L2 + INodeFile", L2), ("L3 tutto il freddo", L3)):
        print(f"  {lv:32} {b/1e6:7.1f} MB  disco {b/R*100:5.1f}%  zstd64K {b*(1-ovh/r)/R*100:5.1f}%")
