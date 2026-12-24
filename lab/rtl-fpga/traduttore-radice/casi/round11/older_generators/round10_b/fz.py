import sys, os, random, time, collections, re
sys.path.insert(0, "/tmp/rev_g10_b"); import mine, gen
from multiprocessing import Pool
def one(a):
    seed, n, nclk, ticks = a; r = random.Random(f"chip{seed}-{n}"); d = f"/tmp/rev_g10_b/w/f{seed}_{n}"; os.makedirs(d, exist_ok=True); f = f"{d}/c.sv"; text, ck = gen.module("c", r, n or r.randrange(2, 9), nclk); open(f, "w").write(text); t = time.time()
    try: res = mine.run([f], "c", ck, ticks=ticks, lowered=os.environ.get("LOW") or False)
    except Exception as e: import traceback; res = ("BROKEN", repr(e)[:200] + traceback.format_exc()[-400:].replace("\n", "/"))
    if res[0] in ("same", "stop"): import shutil; shutil.rmtree(d, ignore_errors=True)
    return seed, ck, res, time.time() - t
if __name__ == "__main__":
    s0, cnt, n, nclk, ticks, jobs = (int(x) for x in sys.argv[1:7]); lim = float(sys.argv[7]) if len(sys.argv) > 7 else 100; t0 = time.time(); tot = collections.Counter(); why = collections.Counter()
    with Pool(jobs, maxtasksperchild=20) as p:
        it = p.imap_unordered(one, [(s, n, nclk or None, ticks) for s in range(s0, s0 + cnt)])
        for _ in range(cnt):
            try: seed, ck, res, dt = it.next(timeout=max(1, lim - (time.time() - t0)))
            except Exception as e: print("TIME", type(e).__name__); break
            tot[res[0]] += 1
            if res[0] == "stop": why[re.sub(r"\S*\d\S*", "#", res[1])[:110]] += 1
            elif res[0] == "two": print("two", seed, ck, res[1][:160])
            elif res[0] != "same": print(seed, ck, *res, f"{dt:.1f}s", flush=True)
        p.terminate()
    print(dict(tot), f"{time.time() - t0:.0f}s"); [print(n, x) for x, n in why.most_common(12)]
