"""python3 -I tr.py new|old FILE TOP: seconds of translation and of notes"""
import sys; F="/tmp/rev_g13_c/%s/lab/rtl-fpga/traduttore-radice/front"%{"new":"repo","old":"old"}[sys.argv[1]]; sys.path.insert(0,F)
import tempfile, tree, netlist, check, shutil, time, os
f,top=sys.argv[2:4]; f=os.path.abspath(f); d=tempfile.mkdtemp(); T=time.time()
def lap(x):
    global T; print(x, round(time.time()-T,1), flush=True); T=time.time()
tree.verilator([f],top,d); lap("verilator"); t=tree.load(d,([f],top,())); c=check.periods(netlist.clocks_of(t)[0])[0]; lap("clocks")
fnx,n=netlist.translate(t,c); lap("translate"); t.doubts(); lap("doubts"); x=n.notes(); lap("notes"); print(len(fnx.nodi), [y[:150] for y in x]); shutil.rmtree(d)
