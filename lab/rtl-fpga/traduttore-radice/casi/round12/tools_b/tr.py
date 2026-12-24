import sys,time,tempfile,cProfile,pstats; sys.path.insert(0,"/tmp/rev_g12_b/tools"); import jd,tree,netlist
f,top,ck=sys.argv[1:4]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=time.time(); p=cProfile.Profile() if len(sys.argv)>4 and sys.argv[4] else None
import signal
def al(*a): raise Exception("alarm")
signal.signal(signal.SIGALRM,al); signal.alarm(int(sys.argv[5]) if len(sys.argv)>5 else 200)
if p: p.enable()
try: x,n=netlist.translate(tree.load(d),jd.parse_clocks(ck),lambda: tree.divisions([f],top)); print(top,len(x.regs),len(x.mems),len(x.nodi),"nodes",round(time.time()-t,1),"s",n.notes())
except BaseException as e: print(top,repr(e)[:200],round(time.time()-t,1))
if p: p.disable(); pstats.Stats(p).sort_stats("cumtime").print_stats(18)
