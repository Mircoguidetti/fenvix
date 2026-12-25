"""run.py GENERATOR SEED SECONDS [plain]: circuits one after the other until the time is over; keeps those that are not `same`"""
import os, sys, time, importlib, collections
A = "/tmp/rev_g12p12_a"; sys.path[:0] = [A + "/tools", os.environ.get("T", A + "/repo") + "/lab/rtl-fpga/traduttore-radice/front"]
os.environ["FRONT_PLAIN"] = "all"
import check
g = importlib.import_module(sys.argv[1]); s = int(sys.argv[2]); end = time.time() + float(sys.argv[3]); c = collections.Counter()
while time.time() < end:
    n = f"c{s}"; text, top, clk = g.gen(s, n); f = f"{A}/tmp/{n}.sv"; open(f, "w").write(text)
    o, d, t = check.apart(60, [f], top, None if False else ["rst"] if "rst" in text else [], clk); c[o] += 1
    if o not in ("same",) or t > 45:
        print(f"{s} {o} {t}s {d[:420]}", flush=True)
        if o != "stop": os.replace(f, f"{A}/findings/rnd/{sys.argv[1]}_{n}.sv")
    if os.path.exists(f): os.remove(f)
    s += 1
print("TOTAL", dict(c), "last", s - 1)
