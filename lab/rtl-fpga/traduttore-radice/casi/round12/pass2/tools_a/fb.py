"""fb.py GENERATORE QUANTI SEME SECONDI: come fz.py, ma a gruppi: prima jd.batch (Verilator di serie, solo uscite), poi check.py (FRONT_PLAIN=all) su chi non e' uguale"""
import collections, importlib, os, random, re, sys, time
os.environ.setdefault("FRONT_PLAIN", "all"); HERE = os.path.dirname(os.path.abspath(__file__)); os.environ["FRONT"] = os.environ["F"]; sys.path[:0] = [HERE, os.environ["F"]]
import check, jd
g, n, s = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); end = time.time() + float(sys.argv[4]); m = importlib.import_module(g); tot = collections.Counter(); why = collections.Counter(); N = 16; k = s; last = s
while k < s + n and time.time() < end:
    jobs = []; T = {}
    for q in range(k, k + N):
        name = f"{g}_{q}"; text, clk = m.module(name, random.Random(f"{g}{q}")); f = f"{os.environ['TMPDIR']}/{name}.sv"; open(f, "w").write(text); jobs.append(([f], name, jd.parse_clocks(clk), (1, 2, 3))); T[q - k] = (f, name, clk)
    got = jd.apart_batch(100, jobs, 300)
    for q, (f, name, clk) in T.items():
        if got.get(q, ("",))[0] in ("same", "stop", "noref"): out, det, sec = {"noref": "no reference"}.get(got[q][0], got[q][0]), got[q][1], 0
        else: out, det, sec = check.apart(60, [f], name, [] if clk else None, clk); out = out if out != "same" else "SAMEcheck"
        tot[out] += 1; r = re.sub(r"\d+", "#", det.split(name)[-1] if out == "stop" else det)[:90] if out in ("stop", "no reference") else ""
        if r: why[out, r] += 1
        if out in check.FAILED or out == "SAMEcheck" or r and why[out, r] == 1: os.replace(f, f"{HERE}/../bad/{name}.sv"); print(name, out, det[:380], got.get(q, ("",))[1][:200] if q in got else "", sec, flush=True)
        else: os.remove(f)
    k += N
for (o, r), c in why.most_common(12): print("REASON", c, o, r)
print("TOT", g, dict(tot), "semi", s, "..", k - 1)
