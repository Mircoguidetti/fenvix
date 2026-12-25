"""python3 -I tm.py FRONTDIR FILE [profile]: seconds of processor for translation and notes"""
import sys,time,os,tempfile,shutil
sys.path.insert(0,sys.argv[1]); sys.setrecursionlimit(20000)
import check,netlist,tree
p=os.path.abspath(sys.argv[2]); f=tempfile.mkdtemp(); os.mkdir(f+"/v")
try:
    tree.verilator([p],"t",f+"/v"); t=tree.load(f+"/v",([p],"t",())); t.doubts(); c=time.process_time()
    def go():
        return netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True)[1]
    if len(sys.argv)>3:
        import cProfile,pstats; pr=cProfile.Profile(); net=pr.runcall(go); pstats.Stats(pr).sort_stats("cumtime").print_stats(22)
    else: net=go()
    d=time.process_time(); n=net.notes(); print(os.path.basename(p),f"translation {d-c:.1f} notes {time.process_time()-d:.1f}",*(x[:300] for x in n),sep=" | ")
except Exception as x: print(os.path.basename(p),type(x).__name__,str(x)[:200])
finally: shutil.rmtree(f)
