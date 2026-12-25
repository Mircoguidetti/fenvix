"""time of the translation alone, and of its notes"""
import sys,time,tempfile,os; sys.path.insert(0,"/tmp/rev_g13_b/repo/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000)
import tree, netlist, check, shutil
for f in sys.argv[1:]:
    top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp(); t0=time.time()
    try:
        tree.verilator([f],top,d); t1=time.time(); t=tree.load(d,([f],top,())); ck=check.periods(netlist.clocks_of(t)[0])[0]
        r=netlist.translate(t,ck); t2=time.time(); n=r[1].notes(); print(top,f"verilator {t1-t0:.1f} translate {t2-t1:.1f} notes {time.time()-t2:.1f}",[x[:80] for x in n],flush=True)
    except tree.Stop as e: print(top,"STOP",str(e)[:150],f"{time.time()-t0:.1f}")
    shutil.rmtree(d)
