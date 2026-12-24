"""the same circuit with the two ways of the translator: each clock on its own (the default) and the general one"""
import sys, os, tempfile, shutil
sys.dont_write_bytecode = True; sys.setrecursionlimit(20000); sys.path.insert(0, "/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front")
import tree, netlist, bench, check
f, top, ck = sys.argv[1], sys.argv[2], check.clocks(sys.argv[3])
for g in (False, True):
    d = tempfile.mkdtemp(prefix="ge_", dir="/tmp/rev_g9_b")
    try:
        tree.verilator([f], top, d); n = netlist.Netlist(tree.load(d), ck, lambda: {}, False, True, g); fnx = n.build(); ref = bench.Reference(d, n, fnx, ck, check.CACHE)
        out = [x for seed, sc, lo in check.RUNS for x in bench.compare(ref, n, fnx, seed, 150, [], sc, lo)]; print(top, "general" if g else "each clock on its own", "differences:", len(out), out[:1])
    finally: shutil.rmtree(d, ignore_errors=True)
