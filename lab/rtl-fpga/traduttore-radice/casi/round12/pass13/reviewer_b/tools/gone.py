import sys,tempfile,os,traceback; sys.path.insert(0,"/tmp/rev_g13_b/repo/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000)
import tree, netlist, check
for f in sys.argv[1:]:
    top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp()
    try:
        tree.verilator([f],top,d); t=tree.load(d,([f],top,())); r=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0]); print(top,"translated"); print(r[1].lost_starts(), r[1].notes())
    except tree.Stop as e: print(top,"STOP",e, traceback.format_exc()[-900:] if "translated" else "")
