"""which model of Verilator differs from us: judge's own pieces, one model at a time"""
import sys,os,tempfile
F="/tmp/rev_g16_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import check,bench,netlist,tree
for f in sys.argv[1:]:
    f=os.path.abspath(f); top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); ck=check.periods(netlist.clocks_of(t)[0])[0]
    fnx,net=netlist.translate(t,ck,None,False,True)
    for o,p in (([],None),(["-O0"],None),([],True)):
        e=tempfile.mkdtemp(); tree.verilator([f],top,e,(),o,None,p); r=bench.Reference(e,net,fnx,{net.port(n):x for n,x in ck.items()},check.CACHE); r.state=[]
        x=[y for y in bench.compare(r,net,fnx,3,100,set(),False) if y[1]=="output"]
        print(top,o,"public" if p else "customer",len(x),[(y[2],hex(y[3]),hex(y[4])) for y in x[:1]],flush=True)
