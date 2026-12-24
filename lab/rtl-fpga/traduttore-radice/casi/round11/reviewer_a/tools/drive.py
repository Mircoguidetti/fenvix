"""python3 -I drive.py GEN SECONDS JOBS [bench|mine|both]   goes on from the last seed; log in log/GEN.txt"""
import sys, os, time, json, importlib, random, re, collections
sys.path.insert(0, "/tmp/rev_g11_a"); sys.path.insert(0, "/tmp/rev_g11_a/gen"); os.environ.setdefault("FRONT_PLAIN", "1")
import mine; sys.path.insert(0, mine.R + "traduttore-radice/front")
import check, signal
from concurrent.futures import ProcessPoolExecutor
GEN, SEC, JOBS, WHAT = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), (sys.argv[4] if len(sys.argv) > 4 else "both")
gen = importlib.import_module(GEN)
D = f"/tmp/rev_g11_a/c/{GEN}"; os.makedirs(D, exist_ok=True); os.makedirs("/tmp/rev_g11_a/log", exist_ok=True); LOG = f"/tmp/rev_g11_a/log/{GEN}.txt"; ST = f"/tmp/rev_g11_a/log/{GEN}.seed"
def work(s):
    name = f"{GEN}_{s}"; f = f"{D}/{name}.sv"; open(f, "w").write(gen.module(name, random.Random(f"{GEN}{s}")))
    a = check.apart(60, [f], name) if WHAT != "mine" else ("-", "", 0)
    if WHAT == "bench" or a[0] == "stop": b = ("-", "")
    else: b = mine.judge([f], name, seed=s)
    if a[0] in ("same", "stop", "-") and b[0] in ("same", "-", "stop"): os.remove(f)
    return s, a, b
if __name__ == "__main__":
    s0 = int(open(ST).read()) if os.path.exists(ST) else 1; end = time.time() + SEC; c = collections.Counter(); stops = collections.Counter(); s = s0
    from concurrent.futures import wait, FIRST_COMPLETED
    with ProcessPoolExecutor(JOBS) as p, open(LOG, "a") as log:
        run = set()
        while time.time() < end or run:
            while time.time() < end and len(run) < JOBS: run.add(p.submit(work, s)); s += 1
            if not run: break
            done, run = wait(run, return_when=FIRST_COMPLETED)
            for x in done:
                try: k, a, b = x.result()
                except Exception as e: print("EXC", repr(e)[:200]); c["exc"] += 1; continue
                c[a[0] + "/" + b[0]] += 1
                if a[0] == "stop": stops[re.sub(r"^\S*[\d.]\S*: |line \d+: |\d+", "", a[1])[:80]] += 1
                line = f"{k} | {a[0]}: {a[1][:200]} | {b[0]}: {b[1][:330]}"; log.write(line + "\n")
                if not (a[0] in ("same", "stop", "-") and b[0] in ("same", "-", "stop")): print(line, flush=True)
    open(ST, "w").write(str(s)); print("SEEDS", s0, s - 1, dict(c)); print(dict(stops.most_common(12)))
