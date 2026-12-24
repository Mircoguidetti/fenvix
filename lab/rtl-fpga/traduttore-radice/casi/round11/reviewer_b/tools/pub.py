"""file pubblici: python3 -I pub.py RADICE GLOB SECONDI SALTA -> giudice in modo auto, 2 processi"""
import sys, glob, re, time, random, multiprocessing as mp; sys.path.insert(0, "/tmp/rev_g11_b"); import jd
def one(f):
    if "chimera" in f or f.startswith("/tmp/pub"): return f, "", "vietato", ""
    s = re.sub(r"//[^\n]*|/\*.*?\*/", "", open(f, errors="replace").read(), flags=re.S); ms = re.findall(r"\bmodule\s+(\w+)", s)
    if not ms or time.time() > END: return f, "", "salto", ""
    tops = [m for m in ms if len(re.findall(rf"\b{m}\b", s)) == 1] or ms
    top = tops[-1]; r = jd.apart(25, [f], top, {}, 200, (1, 2, 3), (), True); return f, top, r[0], str(r[1])[:300]
if __name__ == "__main__":
    fs = sorted(glob.glob(sys.argv[1] + "/" + sys.argv[2], recursive=True)); random.Random(7).shuffle(fs); fs = [f for f in fs if "chimera" not in f][int(sys.argv[4]):]; END = time.time() + float(sys.argv[3]); n = {}; out = open("/tmp/rev_g11_b/log_pub.tsv", "a"); done = 0
    with mp.Pool(2) as p:
        for f, top, k, t in p.imap_unordered(one, fs):
            if k == "salto": continue
            done += 1; n[k] = n.get(k, 0) + 1; print(f, top, k, t, sep="\t", file=out, flush=True)
            if k in ("DIFF", "due", "DIES", "slow"): print(k, f, top, t[:260])
    print(n, "fatti", done, "di", len(fs))
