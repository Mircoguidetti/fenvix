"""Per ogni prova: numero di GC minori e maggiori nella finestra di misura (dopo il riscaldamento)
e tempo medio delle query. Uso: python3 -I gcstats.py"""
import os, re, json, statistics as st, datetime as dt
R = "/opt/exp3/runs"; out = {}
for run in sorted(os.listdir(R)):
    f = f"{R}/{run}/rss.csv"
    if not os.path.exists(f): continue
    rows = open(f).read().splitlines()[1:]
    if len(rows) < 10: continue
    t0, t1 = int(rows[0].split(",")[0]), int(rows[-1].split(",")[0])
    mi = ma = 0
    for l in open(f"{R}/{run}/gc.log"):
        if "->" not in l: continue
        ts = dt.datetime.fromisoformat(l[1:24] + "+00:00").timestamp()
        if t0 <= ts <= t1:
            if "Minor Collection" in l: mi += 1
            elif "Major Collection" in l: ma += 1
    q = [int(m.group(2)) / 1000 for m in (re.match(r"(\d+) q=\d+ ms=(\d+)", l) for l in open(f"{R}/{run}/ctl/queries.log")) if m and t0 <= int(m.group(1)) / 1000 <= t1]
    out[run] = {"minuti": round((t1 - t0) / 60, 1), "GC_minori": mi, "GC_maggiori": ma, "query": len(q), "query_s_media": round(st.mean(q), 3) if q else None}
    cols = rows[0].split(",")
    if len(cols) >= 7:
        c0, c1 = float(rows[0].split(",")[6]), float(rows[-1].split(",")[6])
        out[run]["CPU_core_medi"] = round((c1 - c0) / (t1 - t0), 3)
        out[run]["CPU_s_per_query"] = round((c1 - c0) / max(len(q), 1), 3)
    print(run, out[run])
json.dump(out, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results", "gcstats.json"), "w"), indent=1)
