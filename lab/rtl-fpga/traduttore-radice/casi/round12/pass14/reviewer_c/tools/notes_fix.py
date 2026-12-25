import sys; F="/tmp/rev_g14_c/fix/tree/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import os,tempfile,tree,netlist,check,shutil
for f in sys.argv[1:]:
    top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp(); f=os.path.abspath(f)
    try:
        tree.verilator([f],top,d); t=tree.load(d,([f],top,())); c=check.periods(netlist.clocks_of(t)[0])[0] if netlist.clocks_of(t)[0] else {}
        _,n=netlist.translate(t,c,None,False,True); r=" ; ".join(x[:110] for x in n.notes()) or "-"
    except (tree.Stop,tree.NoReference) as e: r="STOP "+str(e)[:150]
    except Exception as e: r="BROKEN "+repr(e)[:200]
    print(top,"|",open(f).read().split(";",1)[1][-90:-11].strip(),"|",r,flush=True); shutil.rmtree(d)
