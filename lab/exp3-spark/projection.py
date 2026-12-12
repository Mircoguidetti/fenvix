"""Esperimento 3: proiezione a scala grande (executor con heap da 32 e 64 GB), rifatta in due modi.

Cosa si conta: % di RSS totale dell'executor liberata dal prodotto, se la cache cresce in
proporzione all'heap (stessa regola di dimensionamento usata qui: executor.memory scelto
perche' la cache stia nella memoria di Spark).

Ipotesi (dichiarate, NON verificate a quella scala):
  - dati vivi e RSS dell'heap crescono in proporzione a Xmx (misurato qui: ZGC riempie quasi
    tutto Xmx tra un GC minore e l'altro, perche' le query allocano molto);
  - la memoria fuori heap della JVM resta quella misurata (non cresce con Xmx);
  - quota fredda e compressione restano quelle misurate.

Modo A: formula sui totali misurati (hprof + zram).
Modo B: pagina per pagina: per ogni pagina fredda della scala grande si pesca una pagina
        fredda vera (dimensione compressa lz4 misurata pagina per pagina, ricampionamento),
        quota fredda presa da Spark (SizeEstimator) e denominatore preso campione per
        campione dalla serie RSS (parte heap scalata, parte fuori heap fissa).
Uso: python3 -I projection.py
"""
import json, os, re, numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
R = "/opt/exp3/runs"
calc = json.load(open(f"{HERE}/results/calc.json"))
XMX_MEASURED = 6144
rng = np.random.default_rng(1)
out = {}
for cfg in ("rdd10", "rdd40", "df10", "df40"):
    if cfg not in calc: continue
    c = calc[cfg]
    for xmx_gb in (32, 64):
        k = xmx_gb * 1024 / XMX_MEASURED
        # --- modo A
        freed = c["liberati_MB_A"] * k
        rss = c["heap_RSS_media_MB"] * k + c["fuori_heap_MB"]
        a = 100 * freed / rss
        # --- modo B
        sizes = None
        for run in (f"page_{cfg}", f"page_{cfg}b"):
            p = f"{R}/{run}/lz4_cold_pages.npy"
            if os.path.exists(p): sizes = np.load(p); break
        if sizes is None:
            b = None
        else:
            n_cold_pages = int(round(c["freddo_MB_B_spark"] * k * 256))
            comp = rng.choice(sizes, size=n_cold_pages, replace=True).sum() / 2**20
            freedB = n_cold_pages / 256 - comp
            rows = [l.split(",") for l in open(f"{R}/base_{cfg}/rss.csv").read().splitlines()[1:]]
            rssB = np.mean([int(r[4]) * k + int(r[2]) + int(r[3]) for r in rows])
            b = 100 * freedB / rssB
        out[f"{cfg}_{xmx_gb}g"] = {"A_pct_RSS": round(a, 1), "B_pct_RSS": None if b is None else round(float(b), 1)}
        # scenario con SoftMaxHeapSize (solo dove misurato): heap RSS = vivo x rapporto misurato con SoftMax
        soft = {"rdd10": "soft_rdd10_3700m", "df10": "soft_df10_2900m"}.get(cfg)
        if soft and soft in calc:
            ratio = calc[soft]["heap_RSS_media_MB"] / c["vivo_MB"]
            rssS = c["vivo_MB"] * k * ratio + calc[soft]["fuori_heap_MB"]
            out[f"{cfg}_{xmx_gb}g"]["A_pct_RSS_con_SoftMax"] = round(100 * freed / rssS, 1)
            if b is not None:
                rowsS = [l.split(",") for l in open(f"{R}/{soft}/rss.csv").read().splitlines()[1:]]
                rssSB = np.mean([int(r[4]) * k + int(r[2]) + int(r[3]) for r in rowsS])
                out[f"{cfg}_{xmx_gb}g"]["B_pct_RSS_con_SoftMax"] = round(float(100 * freedB / rssSB), 1)
        print(cfg, xmx_gb, "GB:", out[f"{cfg}_{xmx_gb}g"])
json.dump(out, open(f"{HERE}/results/projection.json", "w"), indent=1)
