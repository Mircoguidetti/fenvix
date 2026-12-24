"""show.py FILE TOP CLOCK VARIANTE SEME [N]: tutte le differenze delle uscite, con gli ingressi"""
import os, sys, tempfile; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.environ["F"]]; os.environ["FRONT"] = os.environ["F"]
import jd, tree, netlist
f, top, c, v, s = sys.argv[1:6]; f = os.path.abspath(f); ck = jd.parse_clocks(c); d = tempfile.mkdtemp(); os.mkdir(d + "/t"); os.mkdir(d + "/m"); tree.verilator([f], top, d + "/t"); t = tree.load(d + "/t"); fnx, net = netlist.translate(t, ck)
jd.DIRS.update({n: "IN" for n in net.inputs.values()}); jd.DIRS.update({n: "OUT" for n in net.outputs.values()}); F = jd.Fnx(fnx); ref = jd.Ref([f], top, (), jd.VARIANTS[v], d + "/m", ck)
log = []; old = ref.run
def run(script): log.extend(x[1] for x in script if x[0] == "in"); return old(script)
ref.run = run; df, mv, theirs, mine = jd.drive(F, ref, int(s), 400, jd.consts_of([f]), jd.MODES[(int(s) - 1) % 3]); n = 0; outs = [x for x, _ in F.outs]
for k, (a, b) in enumerate(zip(mine, theirs)):
    bad = {o: (hex(x), hex(b[o])) for o, x in zip(outs, a) if x != b[o]}
    if bad: n += 1; print(k, {q: hex(w[0]) for q, w in log[k].items()}, "->", {q: hex(w[0]) for q, w in log[k + 1].items()}, bad) if n <= int(sys.argv[6] if len(sys.argv) > 6 else 5) else 0
print(n, "tick diversi su", len(mine)); print(net.notes())
