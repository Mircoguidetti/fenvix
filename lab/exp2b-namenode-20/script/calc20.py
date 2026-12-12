#!/usr/bin/env python3
"""Esperimento 2b: quanta DRAM fisica netta si libera, in % della RSS totale della NameNode.
Cosa si conta:
  liberati = byte freddi - byte che restano in RAM dopo la compressione (compressi + spese di zram)
  %        = liberati / RSS totale media misurata (VmRSS: heap + tutto il resto del processo)
Byte freddi in due modi indipendenti:
  A = byte veri copiati dall'heap (heap dump + /proc/pid/mem), analyze_hprof.py
  B = calcolati dal catalogo (fsimage XML) + dimensione degli oggetti dall'istogramma, cold_from_xml.py
Compressione (stesso cold.bin): zram lz4 vero (kernel, mem_used), lz4/zstd in python.
Per i metodi in python si aggiunge la stessa spesa di zram misurata con lz4 (mem_used/compr).
Uso: calc20.py  (legge results/; env SNAP, BJSON, PREFIX, BASE per la prova a 8 milioni di file)"""
import json, os, statistics as st
G = (os.environ.get("RES") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "risultati"))
E = os.environ.get; SNAP = E("SNAP", "S0_snapshot"); BJ = E("BJSON", "big_xml_B.json"); PRE = E("PREFIX", "C"); BASE = E("BASE", "C0_base")
MB = 1e6 / 1  # byte -> MB decimali (1e6); RSS da kB -> MB con /1024 (MiB)
def rss(name):
    rows = [l.split() for l in open(f"{G}/{name}/rss.txt") if len(l.split()) == 5]
    return st.mean(int(r[1]) for r in rows) / 1024 * 1.048576   # MiB -> MB decimali
def histo(cls):
    for l in open(f"{G}/{SNAP}/histo.txt"):
        p = l.split()
        if len(p) >= 4 and p[3] == cls: return int(p[2]) / int(p[1])
an = json.load(open(f"{G}/{SNAP}/analysis.json"))
B = json.load(open(f"{G}/{BJ}"))
fsz = histo("org.apache.hadoop.hdfs.server.namenode.INodeFile"); dsz = histo("org.apache.hadoop.hdfs.server.namenode.INodeDirectory")
coldA = {"file": an["cold_bytes"], "file+cartelle": an["cold_bytes"] + an["ext_dir_bytes"]}
bf = B["cold_files"] * fsz + B["cold_name_bytes"] + B["cold_blockarr_bytes"]
bd = B["cold_dtdirs"] * dsz + B["cold_dtdir_name_bytes"] + B["cold_dtdir_arraylist_bytes"] + B["cold_dtdir_objarr_bytes"]
coldB = {"file": bf, "file+cartelle": bf + bd}
print(f"INodeFile {fsz:.0f} B, INodeDirectory {dsz:.0f} B (istogramma)")
for k in coldA: print(f"byte freddi {k}: A={coldA[k]/MB:.1f} MB  B={coldB[k]/MB:.1f} MB  diff={(coldA[k]-coldB[k])/coldA[k]*100:+.3f}%")
comp = {"file": json.load(open(f"{G}/{SNAP}/cold.bin.compress.json")),
        "file+cartelle": json.load(open(f"{G}/{SNAP}/cold_ext.bin.compress.json"))}
cfgs = [c for c in sorted(os.listdir(G)) if c.startswith(PRE) and os.path.exists(f"{G}/{c}/rss.txt")]
R = {c: rss(c) for c in cfgs}
print("RSS media (MB):", {c: round(v) for c, v in R.items()})
out = []
for k in ("file", "file+cartelle"):
    c = comp[k]; n = c["bytes"]; ovh = c["zram_lz4_mem_used"] / c["zram_lz4_compr"]
    remain_frac = {  # frazione dei byte freddi che resta in RAM
        "zram lz4 (misurato nel kernel)": c["zram_lz4_mem_used"] / n,
        "zstd1 4KB (+spesa zram)": c["zstd1_4k"] * ovh / n,
        "zstd3 4KB (+spesa zram)": c["zstd3_4k"] * ovh / n,
        "zstd3 4KB dizionario (+spesa zram)": c["zstd3_4k_dict_secondhalf"] / c["zstd3_4k_dict_secondhalf_bytes"] * ovh,
        "zstd3 64KB nel prodotto (+spesa zram)": c["zstd3_64k"] * ovh / n,
    }
    for m, rf in remain_frac.items():
        for cf in cfgs:
            fa = coldA[k] * (1 - rf) / MB; fb = coldB[k] * (1 - rf) / MB
            same = fa / R[cf] * 100; vsC0 = (R[BASE] - (R[cf] - fa)) / R[BASE] * 100
            out.append(dict(freddi=k, compressione=m, config=cf, liberati_A_MB=round(fa), liberati_B_MB=round(fb),
                            pct_stessa_config_A=round(same, 1), pct_stessa_config_B=round(fb / R[cf] * 100, 1),
                            pct_vs_C0_base=round(vsC0, 1)))
print(f"{'freddi':14}{'compressione':40}{'config':14}{'lib.A':>7}{'lib.B':>7}{'%A':>6}{'%B':>6}{'%vsC0':>7}")
for o in out:
    print(f"{o['freddi']:14}{o['compressione']:40}{o['config']:14}{o['liberati_A_MB']:7}{o['liberati_B_MB']:7}"
          f"{o['pct_stessa_config_A']:6}{o['pct_stessa_config_B']:6}{o['pct_vs_C0_base']:7}")
json.dump(dict(rss=R, coldA=coldA, coldB=coldB, righe=out), open(f"{G}/calc20_{SNAP}.json", "w"), indent=1)
