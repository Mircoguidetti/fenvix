import os,sys,tempfile
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import tree as T, netlist, check
f=sys.argv[1]; n=os.path.basename(f)[:-3]; d=tempfile.mkdtemp()
T.verilator([f],n,d); t=T.load(d,([f],n,())); c=check.clocks(sys.argv[2]) if len(sys.argv)>2 else check.periods(netlist.clocks_of(t)[0])[0]
fnx,net=netlist.translate(t,c,lambda:T.divisions([f],n),False,True)
print("in",fnx.ingressi); print("out",fnx.uscite)
for i,x in fnx.nodi.items(): print(i,x)
for i,x in fnx.regs.items(): print("REG",i,x,fnx.dom_reg[i])
print("areset",fnx.areset); print("mems",{k:{a:b for a,b in v.items()} for k,v in fnx.mems.items()}, fnx.dom_memw); print("added",net.added_ids,"level",[s.kind for s in net.senses.values() if s.level],"latches",net.latches); print(net.notes())
