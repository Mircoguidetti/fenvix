"""run.py GEN COUNT SEED [PROCS]: judge circuits of my generator; prints the bad ones, saves them"""
import sys, os, random, collections, re, time
sys.path.insert(0, "/tmp/rev_g13_b/repo/lab/rtl-fpga/traduttore-radice/front"); sys.path.insert(0, "/tmp/rev_g13_b/tools")
import check, importlib
from concurrent.futures import ThreadPoolExecutor
g = importlib.import_module(sys.argv[1]); n, s = int(sys.argv[2]), int(sys.argv[3]); D = f"/tmp/rev_g13_b/findings/{sys.argv[1]}"; os.makedirs(D, exist_ok=True)
def one(k):
    name = f"c{k}"; text = g.make(name, random.Random(f"{sys.argv[1]}{k}")); f = f"{D}/{name}.sv"; open(f, "w").write(text); ck = getattr(g, "CLOCKS", "clk=2")
    r = check.apart(90, [f], name, [], ck)
    if r[0] in ("same", "partial", "stop", "two answers", "no reference"): os.remove(f)
    return k, *r
tot, why, t0 = collections.Counter(), collections.Counter(), time.time()
with ThreadPoolExecutor(int(sys.argv[4]) if len(sys.argv) > 4 else 2) as p:
    for k, o, text, sec in p.map(one, range(s, s + n)):
        tot[o] += 1; w = re.sub(r"\b[\w.]*\d+[\w.\[\]]*", "#", text)[:150]
        if o in ("stop", "no reference"): why[o, w[-110:]] += 1
        elif o == "two answers": why[o, re.sub(r"\d+", "#", (re.findall(r"NOTE [^;]*", text) or ["-"])[0])[:110]] += 1
        elif o not in ("same", "partial"): print("CASE", k, o, text[:400], sec, flush=True)
        if sum(tot.values()) % 25 == 0: print('..', dict(tot), flush=True)
        if sec > 30: print("SLOW", k, sec)
pass
for x, c in why.most_common(18): print(c, *x)
print(dict(tot), f"{time.time()-t0:.0f}s")
