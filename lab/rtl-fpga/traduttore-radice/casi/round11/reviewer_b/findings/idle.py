"""come jd.judge, ma i clock che il cliente ha dato restano clock anche quando il traduttore li ha fatti diventare ingressi: vanno su e giu' con il periodo dato. L'FNX-IR gira con il suo calendario
(i suoi clock) e a ogni suo tick riceve, per l'ingresso che era un clock, il livello che quel clock ha in quel momento: prima del fronte ('prima') o dopo ('dopo')."""
import sys, os, random, tempfile; sys.path.insert(0, "/tmp/rev_g11_b"); import jd, tree, netlist
f, top, c = sys.argv[1:4]; clocks = jd.parse_clocks(c); d = tempfile.mkdtemp(prefix="i_"); os.mkdir(d + "/t"); tree.verilator([f], top, d + "/t"); t = tree.load(d + "/t")
fnx, net = netlist.translate(t, clocks); F = jd.Fnx(fnx); lost = [n for n in clocks if n not in fnx.clocks]
print(top, "| clock dati:", c, "| clock nell'FNX-IR:", dict(fnx.clocks), "| ingressi nell'FNX-IR:", [n for _, n, _ in F.ins], "| clock diventati ingressi:", lost)
jd.DIRS.update({n: "IN" for n in net.inputs.values()}); jd.DIRS.update({n: "OUT" for n in net.outputs.values()})
ref = jd.Ref([f], top, (), [], jd.mk(d + "/s"), clocks)
for how in ("prima", "dopo"):
    r = random.Random(1); script = [("clk", {n: 0 for n in clocks}), ("in", {p[1]: [0] for p in ref.ins}), ("eval",)]; mine, at = [], []; R, M = list(F.R), [list(m) for m in F.M]; t = -1; used = F.used
    for k in range(200):
        t += 1; D = jd.edges(F.clocks, t) & used
        if D or not k: vals = {p[1]: [r.getrandbits(p[2])] for p in ref.ins}   # gli ingressi cambiano solo prima di un tick attivo dell'FNX-IR: e' il suo contratto
        script += [("in", vals), ("eval",), ("out",)]
        if D:   # tick attivo dell'FNX-IR
            given = [vals[n][0] if n in vals else jd.lev(*clocks[n], t - (how == "prima")) for _, n, _ in F.ins]; O, N = F.go(given, R, M, D); R = N; mine.append((k, dict(zip([n for n, _ in F.outs], O))))
        script += [("clk", {n: jd.lev(*x, t) for n, x in clocks.items()}), ("eval",)]
    theirs = ref.run(script); bad = [(k, n, o[n], theirs[k][n]) for k, o in mine for n in o if o[n] != theirs[k][n]]
    print(f"  livello {how}: {len(bad)} valori diversi su {sum(len(o) for _, o in mine)}", [f"tick {k} {n}: nostro {a:#x} Verilator {b:#x}" for k, n, a, b in bad[:3]])
