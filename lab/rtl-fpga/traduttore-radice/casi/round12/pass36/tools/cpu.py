import sys,tempfile,time,resource; sys.path.insert(0,"."); sys.setrecursionlimit(20000); import tree as T, netlist, check
f,top=sys.argv[1].rsplit(":",1); d=tempfile.mkdtemp(); c=lambda w:(lambda r:r.ru_utime+r.ru_stime)(resource.getrusage(w))
T.verilator([f],top,d,()); v=c(resource.RUSAGE_CHILDREN); a=c(0); t=T.load(d,([f],top,())); b=c(0); fnx,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0]); e=c(0)
print(top,f"verilator {v:.0f} s, read {b-a:.0f} s, translate {e-b:.0f} s (cpu)",len(fnx.nodi),resource.getrusage(0).ru_maxrss>>10,"MB")
