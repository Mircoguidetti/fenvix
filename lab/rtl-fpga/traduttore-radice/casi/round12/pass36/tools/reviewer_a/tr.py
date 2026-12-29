"""tr.py DIR(front) FILE:TOP [CLOCK] : time of the translation only, and notes"""
import sys, os, tempfile, time, shutil
sys.path.insert(0, sys.argv[1]); sys.setrecursionlimit(20000)
import tree, netlist, check
f,top=sys.argv[2].rsplit(':',1); d=tempfile.mkdtemp(); s=time.process_time(); tree.verilator([f],top,d); a=time.process_time(); t=tree.load(d,([f],top,()))
b=time.process_time()
try:
    fnx,net=netlist.translate(t,check.clocks(sys.argv[3]) if len(sys.argv)>3 else check.periods(netlist.clocks_of(t)[0])[0],lambda: tree.divisions([f],top)); n=net.notes(); print(top,f"verilator {a-s:.1f} load {b-a:.1f} translate {time.process_time()-b:.1f} s, regs {len(fnx.regs)} mems {len(fnx.mems)} ops {len(fnx.nodi)}",[x[:260] for x in n])
except tree.Stop as e: print(top,"STOP",str(e)[:300],f"{time.process_time()-b:.1f}")
shutil.rmtree(d)
