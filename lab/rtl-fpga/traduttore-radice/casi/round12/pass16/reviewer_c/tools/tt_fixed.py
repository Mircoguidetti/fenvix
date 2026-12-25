import sys,time,tempfile,os
sys.path.insert(0,"/tmp/rev_g16_c/repo/lab/rtl-fpga/traduttore-radice/front_fixed"); sys.setrecursionlimit(20000)
import tree,netlist,check
f=os.path.abspath(sys.argv[1]); top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp()
s=time.time(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); a=time.time()
net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True)[1]; b=time.time(); x=net.notes(); c=time.time()
print(top,f"verilator {a-s:.1f} translate {b-a:.1f} notes {c-b:.1f}",[y[:60] for y in x],flush=True)
