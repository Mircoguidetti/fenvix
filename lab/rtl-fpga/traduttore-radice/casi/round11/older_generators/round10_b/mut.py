"""mistakes put on purpose in chip-like circuits: does the repo's judge see them? does my own stimulus?"""
import sys, os, random, glob, re, time, collections, copy; sys.path.insert(0, "/tmp/rev_g10_b"); import mine, check, mutants, tree, netlist, tempfile, shutil
from multiprocessing import Pool
def more(fnx):
    out = []
    for i, (r, v, e) in list(fnx.areset.items()):
        out.append(("areset lost", lambda i=i: fnx.areset.pop(i)))
        out.append(("areset value", lambda i=i, r=r, v=v, e=e: fnx.nodi.__setitem__(v, ("const", fnx.nodi[v][1], [], [fnx.nodi[v][3][0] ^ 1]))))
    for i, d in fnx.regs.items():
        n = d["next"]
        out.append(("register stuck", lambda d=d, i=i: d.__setitem__("next", i)))
    for m, d in fnx.mems.items():
        for k in range(len(d["scritture"])): out.append(("write lost", lambda d=d, k=k, m=m: (d["scritture"].pop(k), fnx.dom_memw[m].pop(k))))
    return out
def spoiler(seed):
    def spoil(fnx):
        r = random.Random(seed); groups = collections.defaultdict(list)
        for kind, put in mutants.mistakes(fnx) + more(fnx): groups[kind].append(put)
        kind = r.choice(sorted(groups)); r.choice(groups[kind])(); return kind
    return spoil
def one(job):
    f, top, ck, s = job; t0 = time.time(); clock = ",".join(f"{n}={p}@{q}" for n, (p, q) in ck.items()) if ck else None
    try:
        d = tempfile.mkdtemp(prefix="m_", dir="/tmp/rev_g10_b/w")
        tree.verilator([f], top, d); t = tree.load(d); resets = netlist.clocks_of(t)[1]; c = ck or {n: ((2, 0), (6, 1))[k > 0] for k, n in enumerate(sorted(netlist.clocks_of(t)[0]))}
        clock = ",".join(f"{n}={p}@{q}" for n, (p, q) in c.items()); shutil.rmtree(d)
        theirs = check.judge([f], top, list(resets), clock, spoil=spoiler(s))
        d = tempfile.mkdtemp(prefix="m_", dir="/tmp/rev_g10_b/w"); tree.verilator([f], top, d); t = tree.load(d); fnx, net = netlist.translate(t, c, lambda: tree.divisions([f], top), False, True); shutil.rmtree(d); kind = spoiler(s)(fnx)
        try: r = mine.run([f], top, c, ticks=1500, second=False, tr=(fnx, net, None, c))
        except KeyError as e: r = ("err", repr(e))
        return f, s, kind, theirs[0], r[0], r[1], time.time() - t0
    except (tree.Stop, tree.NoReference) as e: return f, s, "-", "stop", "stop", "", 0
    except Exception as e: return f, s, "-", "err", "err", repr(e)[:200], 0
if __name__ == "__main__":
    import batch; J = []; s0, n, jobs, lim = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]), float(sys.argv[4]); T = collections.Counter(); K = collections.Counter(); t0 = time.time()
    for g in sys.argv[5].split(","):
        for name, p, top, ck in batch.split(g): J += [(p, top, ck, f"{name}{s}") for s in range(s0, s0 + n)]
    random.Random(1).shuffle(J)
    with Pool(jobs, maxtasksperchild=20) as p:
        it = p.imap_unordered(one, J)
        for _ in J:
            try: f, s, kind, a, b, text, dt = it.next(timeout=max(1, lim - time.time() + t0))
            except Exception as e: print("TIME", type(e).__name__); break
            T[a, b] += 1; K[kind, a, b] += a != "different"
            if a != "different" and b == "different": print(s, kind, "| repo judge:", a, "| mine:", text, flush=True)
            if a == "err" or b == "err": print("ERR", s, kind, text)
        p.terminate()
    print({f"{a}/{b}": n for (a, b), n in T.items()}, f"{time.time() - t0:.0f}s"); print({k: n for k, n in K.items() if n})
