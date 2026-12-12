"""Compare normal runs (base1..3) with compressed runs (sq1..3).
Usage: python3 -I analyze.py <runs_dir>
"""
import os, sys, statistics as st

R = sys.argv[1]

def phases(run):
    work, tools, start, t0, t_end = {}, {}, None, None, None
    for l in open(f"{R}/{run}/phases.log"):
        ts, p, *rest = l.split(); ts = int(ts)
        if p == "work":
            start = ts; turn = rest[0]; t0 = t0 or ts
        elif p == "wait" and start is not None:
            work[turn] = ts - start; tools[turn] = rest[1].split("=")[1]
        elif p == "done":
            t_end = ts
    return work, tools, t_end - t0

def mem(run):
    rows = [l.split() for l in open(f"{R}/{run}/mem.tsv").read().splitlines()[1:]]
    w = [int(x[1]) for x in rows if x[4] == "wait"]
    return sum(w) / len(w)

def sq(run):
    p = f"{R}/{run}/squeeze.tsv"
    if not os.path.exists(p):
        return None
    rows = [l.split() for l in open(p).read().splitlines()[1:]]
    z = [int(r[7]) for r in rows if r[0] == "squeeze"]
    q = [int(r[2]) for r in rows if r[0] == "quiet_wait_ms"]
    return {"zram_mb": sum(z) / len(z), "valves": sum(r[0] == "valve" for r in rows),
            "squeezes": len(z), "quiet_ms": sum(q) / len(q)}

def hover(run):
    out, o = [], None
    for l in open(f"{R}/{run}/lsp.log"):
        ts, kind, *_ = l.split()
        if kind == "open": o = int(ts)
        elif kind == "response" and o: out.append(int(ts) - o); o = None
    return out

res = {}
for g in ("base", "sq"):
    for i in (1, 2, 3):
        run = f"{g}{i}"
        if not os.path.exists(f"{R}/{run}/phases.log"):
            continue
        work, tools, total = phases(run)
        res[run] = dict(work=sum(work.values()), total=total, wait_mem=mem(run), sq=sq(run),
                        hover=hover(run), per_tool={}, tools=tools, w=work)
        for t, ms in work.items():
            res[run]["per_tool"].setdefault(tools[t], []).append(ms)

print("run    work_ms  session_s  wait_ram_mb  zram_mb  total_wait_mb  valves  quiet_ms  hover_ms")
for run, r in res.items():
    s = r["sq"] or {}
    z = s.get("zram_mb", 0)
    print(f"{run:6} {r['work']:7}  {r['total']/1000:9.1f}  {r['wait_mem']:11.0f}  {z:7.0f}  {r['wait_mem']+z:13.0f}"
          f"  {s.get('valves','-'):>6}  {s.get('quiet_ms',0):8.0f}  {r['hover']}")

def grp(g, key):
    return [res[r][key] for r in res if r.startswith(g)]

bw, sw = grp("base", "work"), grp("sq", "work")
bt, stt = grp("base", "total"), grp("sq", "total")
bm = grp("base", "wait_mem")
sm = [res[r]["wait_mem"] + res[r]["sq"]["zram_mb"] for r in res if r.startswith("sq")]
if bw and sw:
    print()
    print(f"work time   normal {st.mean(bw):.0f} ms (range {min(bw)}-{max(bw)})  compressed {st.mean(sw):.0f} ms (range {min(sw)}-{max(sw)})  change {100*(st.mean(sw)/st.mean(bw)-1):+.1f}%")
    print(f"session     normal {st.mean(bt)/1000:.1f} s  compressed {st.mean(stt)/1000:.1f} s  change {100*(st.mean(stt)/st.mean(bt)-1):+.2f}%")
    print(f"wait memory normal {st.mean(bm):.0f} MB  compressed (RAM + zram) {st.mean(sm):.0f} MB  saving {100*(1-st.mean(sm)/st.mean(bm)):.0f}%")
    print()
    print("per tool, mean ms (normal -> compressed):")
    tools = sorted({t for r in res.values() for t in r["per_tool"]})
    for t in tools:
        b = [x for r in res if r.startswith("base") for x in res[r]["per_tool"].get(t, [])]
        s = [x for r in res if r.startswith("sq") for x in res[r]["per_tool"].get(t, [])]
        if b and s:
            print(f"  {t:10} {st.mean(b):7.0f} -> {st.mean(s):7.0f}  (n={len(b)},{len(s)})")
