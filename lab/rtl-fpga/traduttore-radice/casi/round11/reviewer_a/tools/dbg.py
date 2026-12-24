import sys, os, tempfile
R = os.environ.get("REPO", "/tmp/rev_g11_a/repo") + "/lab/rtl-fpga/traduttore-radice/front/"; sys.path.insert(0, R); sys.setrecursionlimit(20000)
import tree, netlist
f, top = sys.argv[1:3]; d = tempfile.mkdtemp(prefix="dbg_"); tree.verilator([f], top, d); t = tree.load(d)
for v, (n, x) in t.variables.items(): print(n, x.get("varType"), "const" if x.get("isConst") else "", "param" if x.get("isParam") else "", (x.get("valuep") or [{}])[0].get("type"), str((x.get("valuep") or [{}])[0].get("initsp", ""))[:200])
ck, _ = netlist.clocks_of(t); fnx, net = netlist.translate(t, {n: (2, 0) for n in ck}, lambda: tree.divisions([f], top, ()), False, False)
print({net.names[v]: x for v, x in net.init_array.items()}, {net.names[v]: x for v, x in net.init.items()}); print(d)
