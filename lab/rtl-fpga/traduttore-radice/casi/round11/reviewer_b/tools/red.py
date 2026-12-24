"""riduttore: python3 -I red.py FILE TOP CLOCKS SEED TICKS -> toglie righe finche' resta DIFF"""
import sys, re, os; sys.path.insert(0, "/tmp/rev_g11_b"); import jd
f, top, c, seed, ticks = sys.argv[1:6]; src = open(f).read(); cl = jd.parse_clocks(c); want = sys.argv[6] if len(sys.argv) > 6 else "DIFF"
def bad(t):
    p = f"/tmp/rev_g11_b/work/red/{top}.sv"; os.makedirs(os.path.dirname(p), exist_ok=True); open(p, "w").write(t)
    return jd.apart(25, [p], top, cl, int(ticks), (int(seed), int(seed) + 1, int(seed) + 2))[0] == want
def pieces(t): return re.split(r"(?<=;)(?= always| assign)|\n", t)
lines = [x for x in pieces(src) if x.strip()]; assert bad("\n".join(lines))
done = False
while not done:
    done = True
    for k in range(len(lines)):
        if lines[k].startswith(("//C", "module", "endmodule")) or lines[k].strip().startswith("assign o"): continue
        t = lines[:k] + lines[k + 1:]
        if bad("\n".join(t)): lines = t; done = False; break
print("\n".join(lines))
