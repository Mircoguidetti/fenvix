"""generic reducer: red.py FILE TOP PREDICATE  (PREDICATE: 'broken' or 'diff') ; removes chunks of tokens/lines"""
import sys, re, os, time; sys.path.insert(0, "/tmp/rev_g10_b"); import mine, tree
def test(text, top, ck, kind, ticks):
    f = f"/tmp/rev_g10_b/w/red{os.getpid()}.sv"; open(f, "w").write(text)
    try:
        if kind == "broken":
            try: mine.translate([f], top, ck); return False
            except (tree.Stop, tree.NoReference): return False
            except Exception as e: return True
        if kind == "check": import check; r = check.judge([f], top, None, ",".join(f"{n}={p}@{q}" for n, (p, q) in ck.items()) if ck else None); return r[0] == "different"
        if kind == "two2":
            if test.__dict__.setdefault("n", 0) is None: pass
            tr = mine.translate([f], top, ck); r = mine.run([f], top, ck, ticks=ticks, second=False, tr=tr, seeds=(1,))
            return r[0] == "different" and mine.run([f], top, ck, ticks=ticks, second=False, tr=tr, seeds=(1,), opts=("-O0",))[0] == "same"
        return mine.run([f], top, ck, ticks=ticks, second=kind == "diff")[0] == ("different" if kind != "two" else "two")
    except Exception: return False
TOK = False
def units(text): return re.findall(r"\s+|\w+|[^\s\w]", text) if TOK else [m.group(0) for m in re.finditer(r"[^;\n]*[;\n]|[^;\n]+$", text)]
def reduce(text, top, ck, kind, ticks=300, limit=100):
    t0 = time.time(); parts = units(text); n = max(1, len(parts) // 2)
    while n and time.time() - t0 < limit:
        i = 0
        while i < len(parts) and time.time() - t0 < limit:
            c = parts[:i] + parts[i + n:]
            if test("".join(c), top, ck, kind, ticks): parts = c
            else: i += n
        n //= 2
    return "".join(parts)
if __name__ == "__main__":
    TOK = "tok" in sys.argv; sys.argv = [x for x in sys.argv if x != "tok"]; a = sys.argv; ck = {x.split("=")[0]: tuple(map(int, (x.split("=")[1] + "@0").split("@")[:2])) for x in a[4].split(",")} if len(a) > 4 and a[4] != "auto" else None
    t = open(a[1]).read(); print("start", test(t, a[2], ck, a[3], 300)); r = reduce(t, a[2], ck, a[3], int(a[5]) if len(a) > 5 else 300, float(a[6]) if len(a) > 6 else 100); print(r); open(a[1] + ".min.sv", "w").write(r)
