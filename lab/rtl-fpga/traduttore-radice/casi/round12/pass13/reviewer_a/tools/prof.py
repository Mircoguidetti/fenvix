import sys,os,time,tempfile,cProfile,pstats; sys.path.insert(0,os.environ["F"]); sys.setrecursionlimit(20000); import tree,netlist,check
d=tempfile.mkdtemp(); f=[sys.argv[1]]; tree.verilator(f,sys.argv[2],d); t=tree.load(d,(f,sys.argv[2],()))
if len(sys.argv)>3: p=cProfile.Profile(); p.enable(); fnx,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0]); p.disable()
else: fnx,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0]); t.doubts(); p=cProfile.Profile(); p.enable(); net.notes(); p.disable()
pstats.Stats(p).sort_stats("cumtime").print_stats(22)
import shutil; shutil.rmtree(d)
