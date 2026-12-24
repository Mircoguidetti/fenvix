"""python3 -I tr.py FILE : time of the translation, notes, operations"""
import sys,time,tempfile,os; sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import jd,tree,netlist
for f in sys.argv[1:]:
    _,top,ck=open(f).readline().split(); d=tempfile.mkdtemp(); t0=time.time(); tree.verilator([f],top,d); t1=time.time()
    try:
        t=tree.load(d); x,n=netlist.translate(t,jd.parse_clocks(ck),lambda: tree.divisions([f],top)); print(os.path.basename(f),f"verilator {t1-t0:.1f}s ours {time.time()-t1:.1f}s regs {len(x.regs)} ops {len(x.nodi)}",n.notes(),flush=True)
    except tree.Stop as e: print(os.path.basename(f),"STOP",e,f"{time.time()-t1:.1f}s")
