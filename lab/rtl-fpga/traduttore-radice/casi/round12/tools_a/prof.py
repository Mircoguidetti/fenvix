import sys,os,tempfile,signal,traceback
sys.path.insert(0,os.environ.get('FRONT','/tmp/rev_g12_a/repo/lab/rtl-fpga/traduttore-radice/front')); sys.setrecursionlimit(20000)
import tree,netlist,time,collections
f,top,sec=sys.argv[1],sys.argv[2],int(sys.argv[3]); d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d); c=collections.Counter()
def h(*a):
    s=[x.name for x in traceback.extract_stack(a[1])]; c.update(set(s)); signal.setitimer(signal.ITIMER_REAL,.05)
class E(Exception): pass
t0=time.time()
def go(*a):
    global t0
    if time.time()-t0>sec: raise E
    h(*a)
signal.signal(signal.SIGALRM,go); signal.setitimer(signal.ITIMER_REAL,.05)
try: netlist.translate(t,{"clk":(2,0)},None); print("done %.1f s"%(time.time()-t0))
except E: print("not finished after",sec,"s")
signal.setitimer(signal.ITIMER_REAL,0)
print(c.most_common(12))
