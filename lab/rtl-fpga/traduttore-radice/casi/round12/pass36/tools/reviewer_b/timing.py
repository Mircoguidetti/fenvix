import os,sys,tempfile,time,resource,shutil
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import tree as T, netlist, check
for f in sys.argv[1:]:
    n=os.path.basename(f)[:-3]; d=tempfile.mkdtemp(); a=time.time()
    try:
        T.verilator([f],n,d); b=time.time(); t=T.load(d,([f],n,())); g=check.periods(netlist.clocks_of(t)[0])[0]; fnx,net=netlist.translate(t,g,lambda:T.divisions([f],n),False,True); x=f"{len(fnx.nodi)} nodes, {len(fnx.regs)} regs, {len(fnx.mems)} mems; notes {[q[:90] for q in net.notes()]}"
    except (T.Stop,T.NoReference) as e: b=b if 'b' in dir() else time.time(); x="STOP "+str(e)[:200]
    print(n,f"verilator {b-a:.1f} s, translation {time.time()-b:.1f} s |",x,resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10,"MB",flush=True); shutil.rmtree(d)
