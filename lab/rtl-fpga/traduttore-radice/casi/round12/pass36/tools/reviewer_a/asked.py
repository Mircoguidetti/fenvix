"""asked.py FILE:TOP CLOCK : the names that proof.py asks about, and the registers of the netlist that it does not"""
import sys, tempfile
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import proof, tree as T, netlist, check
f,top=sys.argv[1].rsplit(':',1); d=tempfile.mkdtemp(); T.verilator([f],top,d); t=T.load(d,([f],top,())); clk=check.clocks(sys.argv[2]) if len(sys.argv)>2 else check.periods(netlist.clocks_of(t)[0])[0]
seen=set(); real=proof.Proof.ask
def ask(self,m,rules,pairs,*a): seen.update(x[0] for x in pairs); return real(self,m,rules,pairs,*a)
proof.Proof.ask=ask; fnx,net=netlist.translate(t,clk,lambda: T.divisions([f],top),False,True); p=proof.Proof(net,fnx,d,{net.port(n):x for n,x in clk.items()})
print(top,'|',p.said().strip(', '),'| asked:',sorted(seen),'| registers never asked:',sorted({x['nome'] for x in fnx.regs.values()}-seen))
