"""Esperimento 3: calcolo della DRAM fisica netta liberata, rifatto in due modi indipendenti.

Cosa si conta: MB di DRAM che si libererebbero se gli oggetti freddi (cache delle partizioni
non lette) stessero in pagine separate, chiuse e compresse in zram; diviso per la RSS totale
media dell'executor con ZGC normale (stessa configurazione, prova "base").

  A = byte freddi dall'heap dump (oggetto per oggetto)  -  memoria usata da zram (mem_used) per quei byte
  B = dimensione dei blocchi freddi secondo Spark (SizeEstimator, API REST)  x  (1 - 1/rapporto lz4 per pagina)

Uso: python3 -I calc.py  (legge /opt/exp3/runs, scrive results/calc.json)
"""
import json, os, re, statistics as st

R = "/opt/exp3/runs"
MB = 2**20

def num(path, key):
    return float(re.search(key + r"=([0-9.]+)", open(path).read()).group(1))

def rss(run):
    rows = [l.split(",") for l in open(f"{R}/{run}/rss.csv").read().splitlines()[1:]]
    col = lambda i: [int(r[i]) for r in rows]
    return {"VmRSS": st.mean(col(1)), "RssAnon": st.mean(col(2)), "RssFile": st.mean(col(3)), "RssShmem": st.mean(col(4)),
            "VmRSS_min": min(col(1)), "VmRSS_max": max(col(1)), "n": len(rows)}

def live_cold(run):
    t = open(f"{R}/{run}/ana/analysis.txt").read()
    m = re.search(r"byte freddi (\d+) caldi (\d+) totale (\d+)", t)
    return int(m.group(1)) / MB, int(m.group(3)) / MB

def spark_cold(run):
    cold = set(int(x) for x in open(f"{R}/{run}/cold_parts.txt").read().split())
    st_ = json.load(open(f"{R}/{run}/storage.json"))
    big = max(st_, key=lambda r: r["numCachedPartitions"])
    tot = sum(p["memoryUsed"] for p in big["partitions"]) / MB
    c = sum(p["memoryUsed"] for p in big["partitions"] if int(p["blockName"].split("_")[-1]) in cold) / MB
    return c, tot

out = {}
for mode in ("rdd", "df"):
    for hot in ("10", "40"):
        page, base = f"page_{mode}{hot}", f"base_{mode}{hot}"
        if not os.path.exists(f"{R}/{base}/rss.csv") or not os.path.exists(f"{R}/{page}/ana/analysis.txt"): continue
        coldA, live = live_cold(page)
        zused = num(f"{R}/{page}/zram_cold.txt", "usedMB")
        freedA = coldA - zused
        coldB, totB = spark_cold(page)
        lz4r = num(f"{R}/{page}/lz4_cold.txt", "rapporto")
        freedB = coldB * (1 - 1 / lz4r)
        b = rss(base)
        out[f"{mode}{hot}"] = {
            "vivo_MB": round(live), "freddo_MB_A": round(coldA), "quota_fredda_vivo": round(coldA / live, 4),
            "zram_used_MB": zused, "rapporto_zram": round(coldA / zused, 3), "liberati_MB_A": round(freedA),
            "freddo_MB_B_spark": round(coldB), "cache_MB_spark": round(totB), "rapporto_lz4": lz4r, "liberati_MB_B": round(freedB),
            "RSS_media_MB": round(b["VmRSS"]), "RSS_min_max": [b["VmRSS_min"], b["VmRSS_max"]], "campioni": b["n"],
            "heap_RSS_media_MB": round(b["RssShmem"]), "fuori_heap_MB": round(b["RssAnon"] + b["RssFile"]),
            "pct_RSS_A": round(100 * freedA / b["VmRSS"], 1), "pct_RSS_B": round(100 * freedB / b["VmRSS"], 1),
            "pct_vivo_A": round(100 * freedA / live, 1), "pct_vivo_B": round(100 * freedB / live, 1),
            "margine_ZGC_MB": round(b["RssShmem"] - live), "margine_su_vivo": round((b["RssShmem"] - live) / live, 2),
        }
for run in sorted(os.listdir(R)):
    if (run.startswith("soft_") or run.startswith("off_")) and os.path.exists(f"{R}/{run}/rss.csv") and len(open(f"{R}/{run}/rss.csv").readlines()) > 10:
        b = rss(run)
        out[run] = {"RSS_media_MB": round(b["VmRSS"]), "RSS_min_max": [b["VmRSS_min"], b["VmRSS_max"]],
                    "heap_RSS_media_MB": round(b["RssShmem"]), "fuori_heap_MB": round(b["RssAnon"] + b["RssFile"]), "campioni": b["n"]}
os.makedirs(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results"), exist_ok=True)
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results", "calc.json"), "w"), indent=1)
for k, v in out.items(): print(k, v)
