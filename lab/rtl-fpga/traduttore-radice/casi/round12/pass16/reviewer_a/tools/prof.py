import sys,os,tempfile,cProfile,pstats
sys.path.insert(0,os.environ["F"]); sys.setrecursionlimit(20000)
import tree,netlist,check
f,top=sys.argv[1:3]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); t.doubts(); p=cProfile.Profile(); per=check.periods(netlist.clocks_of(t)[0])[0]
p.enable(); _,n=netlist.translate(t,per,None,False,True); n.notes(); p.disable(); pstats.Stats(p).sort_stats("cumtime").print_stats(22)
