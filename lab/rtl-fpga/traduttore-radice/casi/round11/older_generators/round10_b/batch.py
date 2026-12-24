import sys, os, re, time
sys.path.insert(0, "/tmp/rev_g10_b"); import mine
def split(f):
    d = os.path.dirname(os.path.abspath(f)); out = []
    for part in re.split(r"^//@ ", open(f).read(), flags=re.M)[1:]:
        head, _, text = part.partition("\n"); w = head.replace(",", " ").split(); n = w[0]; p = os.path.join(d, n + ".sv"); open(p, "w").write(text)
        top = re.findall(r"^\s*module\s+(\w+)", text, re.M)[-1]; ck = {x.split("=")[0]: tuple(map(int, (x.split("=")[1] + "@0").split("@")[:2])) for x in w[1:] if "=" in x} or None
        out.append((n, p, top, ck))
    return out
if __name__ == "__main__":
    want = set(sys.argv[2:])
    for n, p, top, ck in split(sys.argv[1]):
        if want and n not in want: continue
        t = time.time()
        try: r = mine.run([p], top, ck, ticks=1500)
        except Exception as e: r = ("BROKEN", repr(e)[:300])
        print(f"{n:12} {r[0]:10} {r[1][:420]} [{time.time() - t:.1f}s]", flush=True)
