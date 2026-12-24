"""python3 -I genb.py COUNT SEED CLOCKS[;CLOCKS...] [n]  : gen_clocks circuits with given clocks"""
import sys, os, random
from concurrent.futures import ThreadPoolExecutor
import collections, time
FRONT = os.environ.get("FRONT", "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
sys.dont_write_bytecode = True
sys.path.insert(0, FRONT)
import check, gen_clocks
count, seed, clocks = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3].split(";"); size = int(sys.argv[4]) if len(sys.argv) > 4 else 7
out = "/tmp/rev_g9_a/genB"
def one(s):
    name = f"b{s}"; text = gen_clocks.module(name, random.Random(f"mine{s}"), size); f = f"{out}/{name}.sv"
    open(f, "w").write(text); c = clocks[s % len(clocks)]
    r = check.apart(90, [f], name, ["rst_n"], c)
    if r[0] in ("same", "stop"): os.remove(f)
    return s, c, *r
t = time.time(); tot = collections.Counter()
with ThreadPoolExecutor(2) as pool:
    for s, c, o, x, sec in pool.map(one, range(seed, seed + count)):
        tot[o] += 1
        if o not in ("same", "stop"): print(s, c, o, x[:250], flush=True)
print(dict(tot), f"{time.time()-t:.0f}s")
