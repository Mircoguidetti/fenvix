"""solo il traduttore, con il tempo: python3 -I tr.py FILE TOP CLOCKS [secondi per il dump]"""
import sys, faulthandler, time, tempfile, os
sys.path.insert(0, "/tmp/rev_g11_b"); import jd, tree, netlist
f, top, c = sys.argv[1:4]; d = tempfile.mkdtemp(prefix="tr_"); 
if len(sys.argv) > 4: faulthandler.dump_traceback_later(float(sys.argv[4]), exit=True)
t0 = time.time(); tree.verilator([f], top, d); t = tree.load(d); t1 = time.time()
try: fnx, net = netlist.translate(t, jd.parse_clocks(c)); print("tradotto", len(fnx.regs), "registri", len(fnx.mems), "memorie", len(fnx.nodi), "nodi", "nodi del grafo", len(net.g.nodes))
except tree.Stop as e: print("FERMATO", e)
print(f"verilator+lettura {t1 - t0:.1f} s, traduzione {time.time() - t1:.1f} s")
