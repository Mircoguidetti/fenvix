"""files written by others: customer's Verilator against the circuit, ports only, random clocks"""
import sys, os, re, random, time, collections, glob, subprocess; sys.path.insert(0, "/tmp/rev_g10_b"); import mine, sample, public
from multiprocessing import Pool
def files():
    out = []
    for d in ("yosys", "vtr", "iverilog", "verilator", "sv-tests"):
        for r, ds, fs in os.walk("/tmp/racc/" + d):
            ds.sort(); out += [os.path.join(r, f) for f in sorted(fs) if f.endswith((".v", ".sv"))]
    return [f for f in out if os.path.isfile(f) and not os.path.islink(f) and os.path.getsize(f) < 60000]
def one(f):
    t = time.time()
    try:
        data = open(f, "rb").read()
        if public.SYSTEM.search(data) or b"$random" in data or b"$urandom" in data: return f, "", ("skip", "sys"), 0
        ms = sample.modules(f)
        if not ms: return f, "", ("skip", "no module"), 0
        r = random.Random(f); top = r.choice(ms); d = __import__("tempfile").mkdtemp(prefix="k_", dir="/tmp/rev_g10_b/w")
        fnx, net, rs, ck = mine.translate([f], top, None)
        if len(ck) > 1: ck = {}; [ck.__setitem__(n, (p := r.choice([2, 4, 6, 8, 10]), r.randrange(p // 2))) for n in sorted(net.clocks) ]; fnx, net, rs, ck = mine.translate([f], top, ck)
        return f, top, mine.run([f], top, ck, ticks=300, tr=(fnx, net, rs, ck)), time.time() - t
    except mine.tree.Stop as e: return f, top, ("stop", str(e)), 0
    except mine.tree.NoReference as e: return f, "", ("noref", str(e)), 0
    except Exception as e: return f, top if "top" in dir() else "", ("BROKEN", repr(e)[:300]), 0
if __name__ == "__main__":
    a, b, jobs, lim = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]); L = files(); random.Random(99).shuffle(L); print(len(L)); L = L[a:b]; T = collections.Counter(); t0 = time.time()
    with Pool(jobs, maxtasksperchild=20) as p:
        it = p.imap_unordered(one, L)
        for _ in L:
            try: f, top, r, dt = it.next(timeout=max(1, lim - time.time() + t0))
            except Exception as e: print("TIME", type(e).__name__); break
            T[r[0]] += 1
            if r[0] in ("two", "different", "BROKEN") or r[0] == "noref" and "g++" in r[1]: print(f[10:], top, r[0], r[1][:250], flush=True)
        p.terminate()
    print(dict(T), f"{time.time() - t0:.0f}s")
