import sys,cProfile,pstats,tempfile,shutil,os
F="/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import check,netlist,tree
f,top=os.path.abspath(sys.argv[1]),sys.argv[2]; d=tempfile.mkdtemp()
tree.verilator([f],top,d); t=tree.load(d,([f],top,())); fnx,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0])
p=cProfile.Profile(); p.enable(); net.notes(); p.disable(); shutil.rmtree(d)
pstats.Stats(p).sort_stats("cumulative").print_stats(18)
