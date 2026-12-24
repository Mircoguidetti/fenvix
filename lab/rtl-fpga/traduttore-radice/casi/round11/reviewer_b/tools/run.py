"""python3 -I run.py GEN SEME N [secondi] [ticks]: prova N circuiti del generatore, 2 processi; scrive log/GEN_SEME.txt, tiene i sorgenti diversi in bad/"""
import sys, os, time, random, collections, importlib, threading
sys.path.insert(0, "/tmp/rev_g11_b"); import jd
from concurrent.futures import ThreadPoolExecutor
LIM = 25
def main(a):
    g = importlib.import_module(a[0]); s0, n = int(a[1]), int(a[2]); lim = float(a[3]) if len(a) > 3 else 90; ticks = int(a[4]) if len(a) > 4 else 300; t0 = time.time(); tot = collections.Counter(); why = collections.Counter()
    for d in ("log", "bad"): os.makedirs("/tmp/rev_g11_b/" + d, exist_ok=True)
    log = open(f"/tmp/rev_g11_b/log/{a[0]}.txt", "a")
    K = 10
    def group(ss):
        if time.time() - t0 > lim: return []
        jobs, names = [], []
        for s in ss:
            name = f"{a[0]}_{s}"; f = f"/tmp/rev_g11_b/work/{name}.sv"; src = g.module(name, random.Random(f"{a[0]}-{s}")); open(f, "w").write(src); c = src.split("\n", 1)[0][3:].split()
            jobs.append(([f], name, jd.parse_clocks(c[0]), (s, s + 1, s + 2))); names.append((s, name, f, c))
        got = jd.apart_batch(45, jobs, ticks); out = []
        for k, (s, name, f, c) in enumerate(names):
            o = got.get(k) or jd.apart(LIM, [f], name, jd.parse_clocks(c[0]), ticks, (s, s + 1, s + 2), c[1:])
            if o[0] in ("same", "stop", "noref"): os.remove(f)
            else: os.replace(f, f"/tmp/rev_g11_b/bad/{name}.sv")
            out.append((s, *o))
        return out
    last = s0; import re
    with ThreadPoolExecutor(2) as p:
        for res in p.map(group, [range(x, min(x + K, s0 + n)) for x in range(s0, s0 + n, K)]):
            for s, o, t in res:
                last = max(s, last); tot[o] += 1; log.write(f"{s}\t{o}\t{t}\n")
                if o in ("stop", "noref"): why[re.sub(r"\S*\d\S*", "#", t)[:110]] += 1
                if o not in ("same", "stop", "due", "noref"): print(s, o, t[:400], flush=True)
    log.flush(); print(dict(tot), f"ultimo {last}, {time.time() - t0:.0f} s"); [print("   ", n, x) for x, n in why.most_common(8)]
main(sys.argv[1:])
