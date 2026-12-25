import sys,time,os,tempfile,shutil
sys.path.insert(0,"/tmp/rev_g14_a/old2/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000)
import check,netlist,tree
p=sys.argv[1]; f=tempfile.mkdtemp(); os.mkdir(f+"/v")
try:
    a=time.time(); tree.verilator([p],"t",f+"/v"); t=tree.load(f+"/v",([p],"t",())); b=time.time(); t.doubts(); c=time.time()
    _,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True); d=time.time(); n=net.notes(); e=time.time()
    print(os.path.basename(p),f"veril {b-a:.1f} doubts {c-b:.1f} TRANSL {d-c:.1f} NOTES {e-d:.1f}",len(n),"notes")
except Exception as x: print(os.path.basename(p),type(x).__name__,str(x)[:150],f"{time.time()-a:.1f}s")
finally: shutil.rmtree(f)
