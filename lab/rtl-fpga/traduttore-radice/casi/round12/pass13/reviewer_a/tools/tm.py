"""tm.py FILE TOP : times of translation and of the remarks. F: folder of front"""
import sys,os,time,tempfile; sys.path.insert(0,os.environ["F"]); sys.setrecursionlimit(20000); import tree,netlist,check,resource
d=tempfile.mkdtemp(); a=time.time(); f=[sys.argv[1]]; tree.verilator(f,sys.argv[2],d); t=tree.load(d,(f,sys.argv[2],())); b=time.time()
try:
    fnx,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0]); c=time.time(); t.doubts(); e=time.time(); p0=time.process_time(); n=net.notes(); g=time.time(); cpu=time.process_time()-p0
    print(sys.argv[2],f"verilator {b-a:.1f} translate {c-b:.1f} doubts {e-c:.1f} notes {g-e:.1f} (cpu {cpu:.1f}) MB {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10}",[x[:160] for x in n])
except tree.Stop as x: print(sys.argv[2],"STOP",x,f"{time.time()-b:.1f}")
import shutil; shutil.rmtree(d)
