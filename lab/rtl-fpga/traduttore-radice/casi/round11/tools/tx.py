import sys; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import tree,netlist,check,tempfile
f,top=sys.argv[1:3]
d=tempfile.mkdtemp(); tree.verilator([f],top,d,()); t=tree.load(d); found=netlist.clocks_of(t); print(found)
for g in ([check.clocks(sys.argv[3])] if len(sys.argv)>3 else check.periods(found[0])[:1]):
    fnx,net=netlist.translate(t,g,lambda: tree.divisions([f],top,()),False,'w' in sys.argv[4:]); print(net.period, fnx.clocks, fnx.dom_reg, fnx.dom_memw); print(fnx.testo())
