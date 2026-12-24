import json, types, sys
c = json.load(open(sys.argv[1] if len(sys.argv) > 1 else "/tmp/rev_g11_a/covi.json")); F = "/tmp/rev_g11_a/repo/lab/rtl-fpga/traduttore-radice/front/"
def allp(code, s):
    for p in code.co_positions():
        if p[0] is not None and p[2] is not None: s.add(tuple(p))
    for k in code.co_consts:
        if isinstance(k, types.CodeType): allp(k, s)
    return s
for f in ("netlist.py", "execute.py", "moment.py", "schedule.py", "graph.py", "tree.py"):
    src = open(F + f, "rb").read().split(b"\n"); al = allp(compile(open(F + f).read(), f, "exec"), set()); hit = {tuple(x) for x in c.get(f, [])}; miss = al - hit
    cov = {}
    for a, b, x, y in hit:   # leaf positions only: a hit whose range is contained
        pass
    seg = {}
    for a, b, x, y in miss:
        if a == b: seg.setdefault(a, set()).add((x, y))
    n = 0; out = []
    for l in sorted(seg):
        t = src[l - 1]
        if b"raise Stop" in t and all(x >= t.index(b"raise Stop") for x, y in seg[l]): continue
        # keep only the maximal ones, without those that contain a hit
        mx = [s for s in seg[l] if not any(o != s and o[0] <= s[0] and o[1] >= s[1] for o in seg[l])]
        mx = [s for s in mx if b"raise Stop" not in t[s[0]:s[1]]]
        if mx and any(y > x for x, y in mx): out.append(f"{l}: " + " || ".join(t[x:y].decode()[:170] for x, y in sorted(mx)))
    print("==", f, len(al), "missed", len(miss)); print("\n".join(out))
