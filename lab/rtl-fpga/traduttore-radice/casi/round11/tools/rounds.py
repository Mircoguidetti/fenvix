import sys; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F)
sys.setrecursionlimit(20000)
import netlist, tree, tempfile, check
f,top,ck,general=sys.argv[1],sys.argv[2],check.clocks(sys.argv[3]),int(sys.argv[4])
d=tempfile.mkdtemp(); tree.verilator([f],top,d,()); t=tree.load(d)
old=netlist.Netlist.fired; 
def show(g,i,depth=6):
    op,w,a,n=g.nodes[i]
    if op=="const": return str(n[0])
    if not a: return f"{op}{w}{n}"
    if depth==0: return f"#{i}"
    return f"{op}{w}{list(n) if n else ''}({', '.join(show(g,x,depth-1) for x in a)})"
k=0
def fired(self,m,was,now):
    global k
    r=old(self,m,was,now); k+=1
    print("ROUND",k,"fired",len(r),"diff",[s.index for s in was if was[s]!=now[s]])
    if k<int(sys.argv[5]):
        for s in was:
            if was[s]!=now[s]: print("  ",s.index,"was",show(self.g,was[s],3)[:200],"now",show(self.g,now[s],5)[:600])
    if k>12: raise SystemExit
    return r
netlist.Netlist.fired=fired
n=netlist.Netlist(t,ck,general=bool(general)); n.build()
