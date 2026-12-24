import sys,os,time,tempfile
sys.path.insert(0,sys.argv[1]); sys.setrecursionlimit(20000)
import tree,netlist,check
d=tempfile.mkdtemp(); f=[os.path.abspath(sys.argv[2])]
tree.verilator(f,sys.argv[3],d); t=tree.load(d); a=time.time()
fn,n=netlist.translate(t,check.clocks("clk=2"),None,False,True); b=time.time(); n.notes(); print(sys.argv[2],len(fn.nodi),"translate",round(b-a,1),"notes",round(time.time()-b,1),flush=True)
