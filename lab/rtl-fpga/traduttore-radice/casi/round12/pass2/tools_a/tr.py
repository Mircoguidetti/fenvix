"""tr.py FRONT FILE TOP CLOCK: tempo della sola traduzione e delle note"""
import os, sys, time, tempfile, shutil
sys.path.insert(0, sys.argv[1]); sys.setrecursionlimit(20000)
import tree, netlist
f, top, c = sys.argv[2:5]; d = tempfile.mkdtemp(); clk = {x.split("=")[0]: (int(x.split("=")[1]), 0) for x in c.split(",")} if c != "-" else {}
try:
    t0 = time.time(); tree.verilator([os.path.abspath(f)], top, d); t = tree.load(d); t1 = time.time()
    try: x, n = netlist.translate(t, clk); t2 = time.time(); k = n.notes(); print(f"verilator+albero {t1-t0:.1f} traduzione {t2-t1:.1f} note {time.time()-t2:.1f} | regs {len(x.regs)} nodi {len(x.nodi)} | {str(k)[:200]}")
    except tree.Stop as e: print("STOP", e, f"{time.time()-t1:.1f}")
finally: shutil.rmtree(d)
