#!/usr/bin/env python3
"""Analisi dei CSV grezzi in risultati/. Stampa le tabelle A, B, C (stesso testo di analisi.awk).
Uso: python3 analisi.py > analisi_py.out   (dalla cartella lab/pool-misura)
Percentili: rango piu' vicino, k = ceil(p*n/100) sul vettore ordinato."""
import glob, os, csv

RETE_US = 14.3  # ntprof NSDI'25, 4K, iodepth 1, tratto di rete NVMe/TCP (docs/ricerca-idee/fonti/RR5001-ntprof-nsdi25.txt r.568-571)

def perc(v, p):
    k = (p * len(v) + 99) // 100
    return v[k - 1]

os.chdir(os.path.dirname(os.path.abspath(__file__)))
print("== A: latenza di un page fault maggiore (us), 1 byte letto da una pagina a caso in swap")
print("backend,campioni,mediana_us,p99_us,residente_mediana_us,mediana_piu_rete_us")
for f in sorted(glob.glob("risultati/A/fault_*.csv")):
    b = f.split("fault_")[1][:-4]
    fa, re_ = [], []
    for r in csv.DictReader(open(f)):
        (fa if r["tipo"] == "fault" else re_).append(int(r["ns"]))
    if not fa:
        continue
    fa.sort(); re_.sort()
    med = perc(fa, 50) / 1000.0
    rete = "%.1f" % (med + RETE_US) if b in ("nbd", "nvmetcp") else "-"
    print("%s,%d,%.1f,%.1f,%.2f,%s" % (b, len(fa), med, perc(fa, 99) / 1000.0, perc(re_, 50) / 1000.0, rete))

def num(x):
    try:
        return float(x)
    except ValueError:
        return None

righeC = []
print()
print("== B: per passo. quota = 1 - (anon+zswap) del cgroup / (anon+zswap) a riposo (righe base); rall = 1 - ops/ops a riposo")
print("prova,passo,livello_pct,parametro,quota_spostata_pct,swap_GB,zswap_GB,ops_s,rall_pct,p50_ms,p99_ms,p99_rel,fault_magg_s")
for f in sorted(glob.glob("risultati/giro[234]/B_*/livelli.csv")):
    prova = f.split("/")[1] + "/" + f.split("/")[2]
    rows = [r for r in csv.DictReader(open(f)) if num(r["ops"]) is not None and num(r["ops"]) > 0]
    base = [r for r in rows if r["parametro"] == "base"]
    if len(base) == 0:
        continue
    ob = sum(num(r["ops"]) for r in base) / len(base)
    mb = sum(num(r["anon"]) + num(r["zswap_current"]) for r in base) / len(base)
    pb = sum(num(r["p99_ms"]) for r in base) / len(base)
    rumore = (max(num(r["ops"]) for r in base) - min(num(r["ops"]) for r in base)) / ob * 100
    seq = []
    for r in rows:
        q = (1 - (num(r["anon"]) + num(r["zswap_current"])) / mb) * 100
        rall = (1 - num(r["ops"]) / ob) * 100
        p99r = num(r["p99_ms"]) / pb
        print("%s,%s,%s,%s,%.1f,%.2f,%.2f,%.0f,%.1f,%.3f,%.3f,%.2f,%.0f" % (prova, r["passo"], r["livello_pct"], r["parametro"], q,
              num(r["swap_current"]) / 1e9, num(r["zswap_current"]) / 1e9, num(r["ops"]), rall,
              num(r["p50_ms"]), num(r["p99_ms"]), p99r, num(r["majflt"]) / 30.0))
        if r["parametro"] not in ("base", "finale"):
            seq.append((q, rall, (p99r - 1) * 100))
    righeC.append((prova, rumore, mb, seq))

print()
print("== C: quota massima di memoria spostata con rallentamento entro la soglia (tutti i passi precedenti entro soglia)")
print("prova,rumore_riposo_pct,memoria_riposo_GB,thr_1pct,thr_5pct,thr_10pct,p99_1pct,p99_5pct,p99_10pct,quota_max_misurata_pct")
for prova, rumore, mb, seq in righeC:
    out = []
    for k in (1, 2):
        for t in (1, 5, 10):
            best = 0.0
            for s in seq:
                if s[k] > t:
                    break
                best = max(best, s[0])
            out.append("%.1f" % best)
    qmax = max([s[0] for s in seq] + [0.0])
    print("%s,%.1f,%.2f,%s,%.1f" % (prova, rumore, mb / 1e9, ",".join(out), qmax))
