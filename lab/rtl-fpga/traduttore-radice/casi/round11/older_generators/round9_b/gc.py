"""the clock generator of the repo, but with clocks whose rising edges fall together (the repo always uses clk=2@0 and clk2=6@1, which never do)"""
import os, sys, time, collections, random, re
from concurrent.futures import ThreadPoolExecutor
sys.dont_write_bytecode = True; sys.path[:0] = ["/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front"]
import check, gen_clocks, tree
seed, n = int(sys.argv[1]), int(sys.argv[2]); D = "/tmp/rev_g9_b/fz/gc"; os.makedirs(D, exist_ok=True); c = collections.Counter(); t0 = time.time()
def one(s):
    if time.time() - t0 > 80: return s, "-", ("not run", "", 0)
    r = random.Random(f"gc{s}"); name = f"y{s}"; text = gen_clocks.module(name, r, 6)
    while "edge clk2" not in text: text = gen_clocks.module(name, r, 6)
    f = f"{D}/{name}.sv"; open(f, "w").write(text); ck = r.choice(["clk=2,clk2=2", "clk=2,clk2=4", "clk=4,clk2=2", "clk=6,clk2=4", "clk=4,clk2=4@1", "clk=4,clk2=6@1"])
    return s, ck, check.apart(60, [f], name, ["rst_n"], ck)
with ThreadPoolExecutor(2) as p:
    for s, ck, (o, t, sec) in p.map(one, range(seed, seed + n)):
        c[o] += 1
        if o not in ("same", "stop", "not run"): print(o.upper(), s, ck, "|", t[:260], f"| {sec}s", flush=True)
print(dict(c), f"{time.time()-t0:.0f}s")
