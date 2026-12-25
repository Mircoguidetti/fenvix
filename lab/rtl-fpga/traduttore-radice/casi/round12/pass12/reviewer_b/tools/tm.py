"""tm.py FILE TOP: seconds of Verilator, of the translation and of the notes"""
import sys,time,tempfile,shutil,os,resource
F="/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import check,netlist,tree
f,top=os.path.abspath(sys.argv[1]),sys.argv[2]; d=tempfile.mkdtemp()
try:
    a=time.time(); tree.verilator([f],top,d); b=time.time(); t=tree.load(d,([f],top,())); c=time.time(); ck=check.periods(netlist.clocks_of(t)[0])[0]
    try: fnx,net=netlist.translate(t,ck); e=time.time(); n=net.notes(); g=time.time(); print(f"verilator {b-a:.1f} load {c-b:.1f} translate {e-c:.1f} notes {g-e:.1f} | {len(fnx.regs)} regs {len(fnx.nodi)} ops {len(n)} notes, {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10} MB, tree {sum(os.path.getsize(os.path.join(d,x)) for x in os.listdir(d))>>20} MB")
    except tree.Stop as x: print("stop",x,f"{time.time()-c:.1f}")
finally: shutil.rmtree(d)
