"""fz.py GENERATORE QUANTI SEME [SECONDI]: circuiti a caso di un modulo di questa cartella con module(nome, r) -> (testo, clock); giudice check.py (FRONT_PLAIN=all)."""
import collections, importlib, os, random, re, sys, time
os.environ.setdefault("FRONT_PLAIN", "all"); HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.environ["F"]]
import check
g, n, s = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]); end = time.time() + float(sys.argv[4] if len(sys.argv) > 4 else 95); m = importlib.import_module(g); tot = collections.Counter(); why = collections.Counter(); keep = {}
for k in range(s, s + n):
    if time.time() > end: break
    name = f"{g}_{k}"; text, clk = m.module(name, random.Random(f"{g}{k}")); f = f"{os.environ['TMPDIR']}/{name}.sv"; open(f, "w").write(text)
    out, det, sec = check.apart(60, [f], name, [] if clk else None, clk); tot[out] += 1
    if out in ("same",): os.remove(f); continue
    r = re.sub(r"\d+", "#", det.split(name)[-1] if out == "stop" else det)[:90] if out in ("stop", "no reference") else ""
    if r: why[out, r] += 1
    if out in check.FAILED or r and why[out, r] == 1:
        os.replace(f, f"{HERE}/../bad/{name}.sv"); print(k, out, det[:380], sec, flush=True)
    else: os.remove(f)
for (o, r), c in why.most_common(12): print("REASON", c, o, r)
print("TOT", g, dict(tot), "semi", s, "..", k)
