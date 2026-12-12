"""Pagine dell'heap (4 KB) classificate con l'istantanea, e quante sono tornate in RAM dopo l'espulsione.
Uso: python3 -I pages.py <run_dir>"""
import sys, numpy as np, json
d = sys.argv[1]
pg = np.fromfile(f"{d}/ana/pages.bin", dtype="<i4").reshape(-1, 2)
cold, hot = pg[:, 0], pg[:, 1]
before = np.frombuffer(open(f"{d}/snap/present_before.bin", "rb").read(), dtype=np.uint8)
after = np.frombuffer(open(f"{d}/present_after.bin", "rb").read(), dtype=np.uint8)
assert len(before) == len(after) == len(pg)
import os
if os.path.exists(f"{d}/present_after_pageout.bin"):
    ap = np.frombuffer(open(f"{d}/present_after_pageout.bin", "rb").read(), dtype=np.uint8)
    print(f"pagine presenti all'istantanea {int(before.sum())}, non espulse dal pageout {int((before & ap).sum())}: escluse dal conteggio")
    before = before & (1 - ap)
cls = {"solo freddi": (cold > 0) & (hot == 0), "misti": (cold > 0) & (hot > 0),
       "solo caldi": (cold == 0) & (hot > 0), "vuote (nessun oggetto vivo)": (cold == 0) & (hot == 0)}
out = {}
for k, m in cls.items():
    m2 = m & (before == 1)
    out[k] = {"pagine": int(m2.sum()), "MB": round(m2.sum() * 4096 / 2**20, 1), "tornate_in_RAM": int((m2 & (after == 1)).sum()),
              "quota_tornata": round(float((m2 & (after == 1)).sum() / max(m2.sum(), 1)), 4),
              "byte_freddi_MB": round(float(cold[m2].sum()) / 2**20, 1)}
    print(f"{k:30s} pagine {out[k]['pagine']:8d} ({out[k]['MB']:8.1f} MB)  tornate in RAM {out[k]['tornate_in_RAM']:8d} ({100*out[k]['quota_tornata']:.2f}%)  byte freddi {out[k]['byte_freddi_MB']} MB")
mixed = cls["misti"]
if mixed.sum():
    f = cold[mixed] / (cold[mixed] + hot[mixed])
    print("pagine miste: quota fredda media %.3f mediana %.3f" % (f.mean(), np.median(f)))
json.dump(out, open(f"{d}/pages_summary.json", "w"), indent=1)
