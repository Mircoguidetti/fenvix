import os, sys, time, collections, random, re
from concurrent.futures import ThreadPoolExecutor
sys.dont_write_bytecode = True
sys.path[:0] = ["/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front", "/tmp/rev_g9_b"]
import check, importlib
import tree; tree.OPTIONS.append('-fno-life-post')   # V3LifePost of 5.054 is wrong for loops with public variables: see findings
gen = importlib.import_module(sys.argv[1]); seed, n = int(sys.argv[2]), int(sys.argv[3]); opt = dict(x.split("=") for x in sys.argv[4:])
D = f"/tmp/rev_g9_b/fz/{sys.argv[1]}"; os.makedirs(D, exist_ok=True); c = collections.Counter(); reasons = collections.Counter(); t0 = time.time(); lim = float(opt.get("t", 85))
def one(s):
    if time.time() - t0 > lim: return s, "-", ("not run", "", 0)
    r = random.Random(f"b{s}"); k = int(opt.get("clocks", 0)) or r.choice([1, 1, 2, 2, 3]); name = f"z{s}"
    text = gen.module(name, r, int(opt.get("n", 5)), k, bool(int(opt.get("known", 0)))); f = f"{D}/{name}.sv"; open(f, "w").write(text)
    ck = []
    for i in range(k): p = r.choice([2, 2, 4, 6, 10]) if k > 1 else 2; ck.append(f"ck{i}={p}@{r.randrange(p // 2) if r.random() < .5 else 0}")
    ck = ",".join(ck); return s, ck, check.apart(60, [f], name, ["rst_n"], ck)
with ThreadPoolExecutor(2) as p:
    for s, ck, (o, t, sec) in p.map(one, range(seed, seed + n)):
        c[o] += 1
        if o not in ("same", "stop", "not run"): print(o.upper(), s, ck, "|", t[:300], f"| {sec}s", flush=True)
        if o == "same" and "does not define" in t: c["undef"] += 1
        if o in ("stop", "no reference"): reasons[o + " " + re.sub(r"\d+|\S*\.\S+", "#", t)[:100]] += 1
for k, v in reasons.most_common(14): print("  ", v, k)
print(dict(c), f"{time.time()-t0:.0f}s")
