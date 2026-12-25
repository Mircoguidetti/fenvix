"""output y1 of case_267101557, where every model of Verilator is wrong, worked out by hand from the text of the circuit: from front/, python3 ../casi/round12/tools/hand3.py"""
import sys,tempfile; sys.path[:0]=["."]; sys.setrecursionlimit(20000)
import tree,netlist,check,bench
top="case_267101557"; f=f"../casi/round12/run12/{top}.sv"; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,()))
c,_=netlist.clocks_of(t); g=check.periods(c)[0]; fnx,net=netlist.translate(t,g); out={net.port(n):x for n,x in g.items()}
e=tempfile.mkdtemp(); tree.verilator([f],top,e,(),["-O0"],public=True); r=bench.Reference(e,net,fnx,out,check.CACHE)
m=next(v for v in r.state if net.names[v].endswith(".m")); old=r.read_outputs; seen=[0,0]
def outputs():
    x=dict(old()); v=(0xffffffff if r.read_state()[m][r.now["c"]] else 0)>>r.now["i"]>>31; seen[0]+=1; seen[1]+=v!=x["y1"]; x["y1"]=v; return x   # all without a sign, because m has none
r.read_outputs=outputs
L=[y for s in (3,9,11,12) for y in bench.compare(r,net,fnx,s,300,set(),False)]
print(top,"times",seen[0],"| Verilator -O0 != hand",seen[1],"| ours != hand in y1",len([y for y in L if y[2]=="y1"]))
