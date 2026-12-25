import sys,tempfile,os,cProfile,pstats; sys.path.insert(0,"/tmp/rev_g13_b/repo/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000)
import tree, netlist, check
f=sys.argv[1]; top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); r=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0])
p=cProfile.Profile(); p.enable(); r[1].notes(); p.disable(); pstats.Stats(p).sort_stats("cumtime").print_stats(22)
