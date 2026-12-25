"""python3 -I show.py FILE TOP : the netlist"""
import sys; F="/tmp/rev_g13_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F)
import tempfile, tree, netlist, check, shutil
f,top=sys.argv[1:3]; d=tempfile.mkdtemp()
tree.verilator([f],top,d); t=tree.load(d,([f],top,())); c=check.periods(netlist.clocks_of(t)[0])[0]
fnx,n=netlist.translate(t,c); print(fnx.uscite, fnx.regs, *(fnx.nodi.items() if isinstance(fnx.nodi,dict) else enumerate(fnx.nodi)),sep="\n"); print(n.notes()); shutil.rmtree(d)
