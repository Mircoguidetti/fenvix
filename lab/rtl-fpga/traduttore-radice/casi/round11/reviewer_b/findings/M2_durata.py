"""quanti tick sono diversi quando il reset attivo alto vale gia' 1 al primo eval (Verilator senza opzioni)"""
import sys, os, tempfile; sys.path.insert(0, "/tmp/rev_g11_b"); import jd, tree, netlist
for f in sys.argv[1:]:
    top = os.path.basename(f)[:-3]; c = jd.parse_clocks(open(f).readline()[3:].split()[0]); d = tempfile.mkdtemp(prefix="m2_"); os.mkdir(d + "/t"); tree.verilator([f], top, d + "/t"); t = tree.load(d + "/t")
    fnx, net = netlist.translate(t, c); jd.DIRS.update({n: "IN" for n in net.inputs.values()}); jd.DIRS.update({n: "OUT" for n in net.outputs.values()}); F = jd.Fnx(fnx); ref = jd.Ref([f], top, (), [], jd.mk(d + "/s"), {n: x for n, x in c.items() if n in fnx.clocks})
    for hold in (3,):
        _, _, theirs, mine = jd.drive(F, ref, 1, 100, [], dict(start=1, hold=hold, rrate=0, hold_rate=.2), False)
        bad = [k for k, (a, b) in enumerate(zip(mine, theirs)) if any(x != b[n] for (n, _), x in zip(F.outs, a))]; print(top, f"reset tenuto {hold} tick: tick diversi {len(bad)} su 100", bad[:8])
