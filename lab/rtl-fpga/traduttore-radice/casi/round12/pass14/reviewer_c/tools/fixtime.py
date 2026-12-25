"""the slow circuit with the equal copies of an index looked at only once"""
import sys; F="/tmp/rev_g14_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import standard, tree, netlist, tempfile, time
old=standard.cuts
def key(t,n): return n["type"], n.get("name") if n["type"]=="CONST" else None, (n.get("name") or "").split(".")[-1].split("__DOT__")[-1], (s.width if (s := t.shape(n.get("dtypep"))) else 0, t.struct(t.at.get(n.get("dtypep"), {})).get("signed")), tuple(key(t,x) for x in tree.children(n))
def cuts(t):
    if t.selects is None:
        s=old(t)
        for k,v in s.items(): s[k]=list({(key(t.wide,x),w):(x,w) for x,w in v}.values())
    return t.selects
standard.cuts=cuts
for f in sys.argv[1:]:
    d=tempfile.mkdtemp(); tree.verilator([f],"t",d); t=tree.load(d,([f],"t",())); a=time.time(); netlist.clocks_of(t); b=time.time(); x,_=netlist.translate(t,{"clk":(2,0)},None,False,True); print(f, "clocks %.1f translate %.1f"%(b-a,time.time()-b), len(x.nodi))
