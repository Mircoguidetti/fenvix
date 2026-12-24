"""files of the small trial already seen (raccolte/esiti/prova-piccola-oggi.tsv only): which ones have more than one clock, and what happens when the clocks rise together"""
import os, sys, time, collections, tempfile, shutil, pickle
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
sys.dont_write_bytecode = True; sys.setrecursionlimit(20000); sys.path.insert(0, "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
import check, public, tree, netlist
R = "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/raccolte/esiti/prova-piccola-oggi.tsv"; C = "/tmp/rev_g9_b/clocks.pkl"; T = time.time()
rows = [l.split("\t")[:2] for l in open(R) if l[0] != "#"]
def clocks(r):
    p = os.path.join("/tmp/racc", r[0])
    try:
        if public.SYSTEM.search(open(p, "rb").read()): return None
        d = tempfile.mkdtemp(prefix="tw_", dir="/tmp/rev_g9_b")
        try: tree.verilator([p], r[1], d); c, rs = netlist.clocks_of(tree.load(d)); return sorted(c), sorted(rs)
        finally: shutil.rmtree(d, ignore_errors=True)
    except BaseException as e: return None
done = pickle.load(open(C, "rb")) if os.path.exists(C) else {}
if len(done) < len(rows):
    todo = [r for r in rows if tuple(r) not in done]
    with ProcessPoolExecutor(2) as p:
        for k in range(0, len(todo), 40):
            if time.time() - T > 80: break
            for r, x in zip(todo[k:k + 40], p.map(clocks, todo[k:k + 40])): done[tuple(r)] = x
    pickle.dump(done, open(C, "wb"))
two = [(r, x) for r, x in done.items() if x and len(x[0]) > 1]; print(len(done), "of", len(rows), "looked at; more than one clock:", len(two), collections.Counter(r[0].split("/")[0] for r, _ in two))
if len(done) == len(rows) and len(sys.argv) > 1:
    def one(a): r, (c, rs) = a; ck = ",".join(f"{n}=2" for n in c); return r, ck, check.apart(60, [os.path.join("/tmp/racc", r[0])], r[1], rs, ck)
    cn = collections.Counter()
    with ThreadPoolExecutor(2) as p:
        for r, ck, (o, t, s) in p.map(one, two):
            cn[o] += 1
            if o not in ("same", "stop"): print(o.upper(), r[0], r[1], ck, "|", t[:250], flush=True)
    print(cn)
