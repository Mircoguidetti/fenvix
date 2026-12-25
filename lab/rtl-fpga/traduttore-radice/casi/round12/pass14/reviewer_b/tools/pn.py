import sys,os; sys.path.insert(0,os.environ["FRONT"]); sys.setrecursionlimit(20000)
import tree,netlist,tempfile,time,cProfile,pstats,cxx
f,n=sys.argv[1:3]; d=tempfile.mkdtemp(); tree.verilator([f],n,d); t=tree.load(d,([f],n,())); 
R=cxx.Reader.__init__
def I(self,tr): a=time.time(); R(self,tr); print("Reader %.1f s, nodes %d"%(time.time()-a,len(tr.at)))
cxx.Reader.__init__=I
a=time.time()
if len(sys.argv)>3: p=cProfile.Profile(); p.enable()
t.doubts()
if len(sys.argv)>3: p.disable(); pstats.Stats(p).sort_stats("tottime").print_stats(12)
print("doubts %.1f"%(time.time()-a))
