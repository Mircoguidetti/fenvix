"""time of the translation only: tr.py FILE TOP [NAME=VALUE...]   (rewrites the parameter default)"""
import sys,os,time,resource,tempfile,shutil
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import tree,netlist
f,top,*subs=sys.argv[1:]
d=tempfile.mkdtemp(prefix="tr_")
try:
    a=time.time(); tree.verilator([f],top,d,()); b=time.time(); t=tree.load(d,([f],top,()))
    found,resets=netlist.clocks_of(t)
    import check
    given=check.periods(found)[0]
    c=time.time(); fnx,net=netlist.translate(t,given,lambda: tree.divisions([f],top,()),False,False); e=time.time()
    print(f"{top}: verilator {b-a:.1f}s load {c-b:.1f}s translate {e-c:.1f}s ops {len(fnx.nodi)} regs {len(fnx.regs)} mem {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10}MB notes {[x[:150] for x in net.notes()]}")
except tree.Stop as e: print("STOP",e)
finally: shutil.rmtree(d,ignore_errors=True)
