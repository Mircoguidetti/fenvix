"""Misura della "pulizia" (12 dicembre 2026). Confronta tre gruppi di prove:
  n_sq  = solo compressione
  n_clf = pulizia completa (full GC) poi compressione
  n_clm = pulizia leggera (GC dei soli oggetti giovani) poi compressione
Cosa si conta (stesse definizioni di analyze.py):
  memoria durante le attese = media di memory.usage del cgroup nei secondi di attesa (mem.tsv)
                              + media della memoria usata dalla zram dopo ogni compressione (squeeze.tsv)
  tempo di lavoro = somma dei tempi di lavoro dei 20 turni (phases.log)
In più: spazzatura tolta dal GC (heapUsed prima - dopo, gchook.log) e pagine tornate dalla zram per turno.
Uso: python3 -I analyze_pulizia.py <runs_dir>
"""
import os, sys, statistics as st

R = sys.argv[1]
GROUPS = ["n_sq", "n_clf", "n_clm"]

def work_ms(run):
    tot, start = 0, None
    for l in open(f"{R}/{run}/phases.log"):
        ts, p, *_ = l.split()
        if p == "work":
            start = int(ts)
        elif p == "wait" and start is not None:
            tot += int(ts) - start; start = None
    return tot

def wait_ram(run):
    rows = [l.split() for l in open(f"{R}/{run}/mem.tsv").read().splitlines()[1:]]
    w = [int(x[1]) for x in rows if x[4] == "wait"]
    return sum(w) / len(w)

def sq_rows(run):
    return [l.split() for l in open(f"{R}/{run}/squeeze.tsv").read().splitlines()[1:]]

def zram(run):
    z = [int(r[7]) for r in sq_rows(run) if r[0] == "squeeze"]
    return sum(z) / len(z)

def swapins_mb(run):
    s = [int(r[8]) for r in sq_rows(run) if r[0] == "work_cost"]
    return sum(s) * 4096 / 1e6 / len(s)

def garbage(run):
    p = f"{R}/{run}/gchook.log"
    if not os.path.exists(p) or os.path.getsize(p) == 0:
        return 0, 0, 0
    rows = [list(map(int, l.split())) for l in open(p)]
    # columns: ts pid ms rss_before rss_after rss_after_1s heapUsed_before heapUsed_after heapTotal_before heapTotal_after
    freed_heap = sum(r[6] - r[7] for r in rows)
    rss_change = sum(r[5] - r[3] for r in rows)
    gc_ms = sum(r[2] for r in rows) - 1000 * len(rows)   # the logged time includes the 1 s wait before logging
    return freed_heap, rss_change, len(rows)

res = {}
print("prova    lavoro_ms  ram_attesa_mb  zram_mb  totale_mb  ritorno_mb/turno  spazzatura_heap_mb  pulizie")
for g in GROUPS:
    for i in (1, 2, 3):
        run = f"{g}{i}"
        if not os.path.exists(f"{R}/{run}/phases.log"):
            continue
        w, ram, z = work_ms(run), wait_ram(run), zram(run)
        fh, rc, n = garbage(run)
        res[run] = (w, ram + z)
        print(f"{run:8} {w:9}  {ram:13.0f}  {z:7.0f}  {ram+z:9.0f}  {swapins_mb(run):16.1f}  {fh:18}  {n:7}")

print()
base = None
for g in GROUPS:
    rs = [v for k, v in res.items() if k[:-1] == g]
    if not rs:
        continue
    w = st.mean(x[0] for x in rs); m = st.mean(x[1] for x in rs)
    if base is None:
        base = (w, m)
    print(f"{g:6} memoria attese {m:6.1f} MB ({100*(m/base[1]-1):+.1f}% rispetto a n_sq)   "
          f"lavoro {w:7.0f} ms ({100*(w/base[0]-1):+.1f}% rispetto a n_sq)   prove={len(rs)}")
