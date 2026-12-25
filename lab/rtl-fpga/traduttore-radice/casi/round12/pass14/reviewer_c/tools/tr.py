"""tr.py new|old FILE TOP: seconds"""
import sys; F="/tmp/rev_g14_c/%s/lab/rtl-fpga/traduttore-radice/front"%{"new":"repo","old":"old"}[sys.argv[1]]; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import tempfile, tree, netlist, check, shutil, time, os, resource
f,top=sys.argv[2:4]; f=os.path.abspath(f); d=tempfile.mkdtemp(); T=time.time(); L=[]
def lap(x):
    global T; L.append(f"{x} {time.time()-T:.1f}"); T=time.time()
try:
    tree.verilator([f],top,d); lap("verilator"); t=tree.load(d,([f],top,())); lap("load"); c=check.periods(netlist.clocks_of(t)[0])[0]; lap("clocks")
    fnx,n=netlist.translate(t,c,None,False,True); lap("translate"); t.doubts(); lap("doubts"); x=n.notes(); lap("notes"); print(*L,"|",len(fnx.nodi),resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10,"MB",[y[:int(os.environ.get("CUT","150"))] for y in x])
except BaseException as e: lap("end"); print(*L,type(e).__name__,str(e)[:300])
finally: shutil.rmtree(d)
