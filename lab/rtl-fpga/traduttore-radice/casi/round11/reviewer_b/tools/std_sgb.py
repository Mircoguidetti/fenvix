"""lo standard IEEE su sgb: il blocco always @* parte UNA volta quando cambiano d o e. Confronto con Verilator di serie, -O0, -O3 e pub, stessi ingressi."""
import sys, os, tempfile; sys.path.insert(0, "/tmp/rev_g11_b"); import jd
f = "/tmp/rev_g11_b/h19/sgb.sv"
for v in ("serie", "O0", "O3", "pub"):
    d = tempfile.mkdtemp(prefix="j_"); ref = jd.Ref([f], "sgb", (), jd.VARIANTS[v] if v != "serie" else [], d + "/x" if not os.mkdir(d + "/x") else "", {"clk": (2, 0)}, ())
    class M: pass
    F = M(); F.ins = [(0, "a", 8), (1, "b", 8)]; F.outs = [("y", 8), ("z", 8)]; F.R = [0, 0, 0, 0xf, 0]; F.M = []; F.regs = [1]; F.mems = []; F.clocks = {"clk": (2, 0)}; F.used = {"clk"}
    def go(given, R, Mm, D):
        dd, e, t, y, z = R; out = [y, z]
        if D and "clk" in D:
            nd, ne = given
            if (nd, ne) != (dd, e):
                dd, e = nd, ne
                if dd & 1: t = dd
                y = t ^ 0xf
                if e & 1: t = e
                z = t
        return out, [dd, e, t, y, z]
    F.go = go
    print(v, jd.drive(F, ref, 1, 300, [], jd.MODES[0])[0]); n = 0
    for s in (1, 2, 3): n += bool(jd.drive(F, ref, s, 300, [], jd.MODES[s % 3])[0])
    print(v, "semi con differenze dallo standard:", n, "su 3")
