import sys,os,tempfile,shutil
sys.path.insert(0,"/tmp/rev_g14_a/repo/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000)
import check,netlist,tree
for p in sys.argv[1:]:
    f=tempfile.mkdtemp(); os.mkdir(f+"/v")
    try:
        tree.verilator([p],"t",f+"/v"); t=tree.load(f+"/v",([p],"t",()))
        _,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True); print("==",os.path.basename(p))
        for n in net.notes(): print("  NOTE",n)
    except (tree.Stop,tree.NoReference) as x: print("==",os.path.basename(p),type(x).__name__,str(x)[:200])
    finally: shutil.rmtree(f)
