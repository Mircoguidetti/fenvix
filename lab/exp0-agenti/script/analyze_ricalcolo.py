"""Misura del "ricalcolo" (12 dicembre 2026). Tre gruppi di prove:
  r_base = nessun prodotto
  r_sq   = solo compressione durante le attese
  r_rc   = ricalcolo (language server e test watcher spenti durante le attese, riaccesi quando il modello
           annuncia un tool che li usa) + compressione del resto
Cosa si conta:
  memoria durante le attese = media di memory.usage del cgroup nei secondi di attesa (fasi "wait" e "soon" di mem.tsv)
                              + media della memoria usata dalla zram dopo ogni compressione (squeeze.tsv; 0 se non c'è)
  lavoro = somma dei tempi di lavoro dei 20 turni (phases.log)
  cpu = CPU usata da tutti i programmi della sandbox in tutta la prova (cpuacct, cpu.txt)
  hover = tempo tra la richiesta dell'agente al language server e la sua risposta (lsp.log), in ms
  riaccensioni = quante volte un programma è stato riacceso all'annuncio del tool (soon) o solo all'inizio del tool (late)
Uso: python3 -I analyze_ricalcolo.py <runs_dir>
"""
import os, sys, statistics as st

R = sys.argv[1]
GROUPS = os.environ.get("GRUPPI", "r_base r_sq r_rc").split()

def work_ms(run):
    tot, start = 0, None
    for l in open(f"{R}/{run}/phases.log"):
        ts, p, *_ = l.split()
        if p == "work":
            start = int(ts)
        elif p == "wait" and start is not None:
            tot += int(ts) - start; start = None
    return tot

def per_tool(run):
    out, start, tool = {}, None, None
    for l in open(f"{R}/{run}/phases.log"):
        ts, p, *rest = l.split()
        if p == "work":
            start = int(ts); tool = rest[1].split("=")[1]
        elif p == "wait" and start is not None:
            out.setdefault(tool, []).append(int(ts) - start); start = None
    return out

def wait_ram(run):
    rows = [l.split() for l in open(f"{R}/{run}/mem.tsv").read().splitlines()[1:]]
    w = [int(x[1]) for x in rows if x[4] in ("wait", "soon")]
    return sum(w) / len(w)

def sq_rows(run):
    p = f"{R}/{run}/squeeze.tsv"
    return [l.split() for l in open(p).read().splitlines()[1:]] if os.path.exists(p) else []

def zram(run):
    z = [int(r[7]) for r in sq_rows(run) if r[0] == "squeeze"]
    return sum(z) / len(z) if z else 0.0

def cpu_ms(run):
    p = f"{R}/{run}/cpu.txt"
    return int(open(p).read().split()[1]) if os.path.exists(p) else 0

def hover(run):
    out, want, skip = [], None, False
    for l in open(f"{R}/{run}/lsp.log"):
        f = l.split()
        ts, kind = int(f[0]), f[1]
        if kind == "started":
            skip = True                     # the next response answers "initialize"
        elif kind == "want":
            want = ts
        elif kind == "response":
            if skip:
                skip = False
            elif want is not None:
                out.append(ts - want); want = None
    return out

def restarts(run):
    rows = sq_rows(run)
    return sum(r[0] == "start_soon" for r in rows), sum(r[0] == "start_late" for r in rows)

res = {}
print("prova    lavoro_ms  cpu_ms  ram_attesa_mb  zram_mb  totale_mb  riaccesi_soon/late  hover_ms")
for g in GROUPS:
    for i in (1, 2, 3):
        run = f"{g}{i}"
        if not os.path.exists(f"{R}/{run}/phases.log"):
            continue
        w, ram, z, c = work_ms(run), wait_ram(run), zram(run), cpu_ms(run)
        so, la = restarts(run)
        res[run] = dict(w=w, m=ram + z, c=c, h=hover(run), pt=per_tool(run))
        print(f"{run:8} {w:9}  {c:6}  {ram:13.0f}  {z:7.0f}  {ram+z:9.0f}  {so:7}/{la:<9}  {res[run]['h']}")

print()
base = None
for g in GROUPS:
    rs = [v for k, v in res.items() if k[:-1] == g]
    if not rs:
        continue
    m = st.mean(x["m"] for x in rs); w = st.mean(x["w"] for x in rs); c = st.mean(x["c"] for x in rs)
    hs = [h for x in rs for h in x["h"]]
    if base is None:
        base = (m, w, c)
    print(f"{g:6} memoria attese {m:6.1f} MB ({100*(m/base[0]-1):+.1f}%)  lavoro {w:6.0f} ms ({100*(w/base[1]-1):+.1f}%)  "
          f"cpu {c/1000:6.1f} s ({100*(c/base[2]-1):+.1f}%)  hover mediana {st.median(hs) if hs else '-'} ms  prove={len(rs)}")

means = {g: st.mean(v["m"] for k, v in res.items() if k[:-1] == g) for g in GROUPS if any(k[:-1] == g for k in res)}
if len(GROUPS) == 3 and all(g in means for g in GROUPS):
    print(f"\n{GROUPS[2]} rispetto a {GROUPS[1]} (solo compressione): memoria {100*(means[GROUPS[2]]/means[GROUPS[1]]-1):+.1f}%")

print("\nper tool, media ms:")
tools = sorted({t for x in res.values() for t in x["pt"]})
for t in tools:
    row = []
    for g in GROUPS:
        v = [ms for k, x in res.items() if k[:-1] == g for ms in x["pt"].get(t, [])]
        row.append(f"{g} {st.mean(v):6.0f} (n={len(v)})" if v else f"{g} -")
    print(f"  {t:10} " + "   ".join(row))
