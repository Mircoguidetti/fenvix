"""apart.py [-n TEXT] FILE...: check.apart as fuzz.py and known.py call it. -n: the note with this text is taken away, as if the translator did not have it"""
import sys,os; sys.path.insert(0,'/tmp/rev_g12p12_c/repo/lab/rtl-fpga/traduttore-radice/front'); import check, netlist
a=sys.argv[1:]
if a[0]=="-n":
    text=a[1]; a=a[2:]; real=netlist.Netlist.remarks
    netlist.Netlist.remarks=lambda self: [x for x in real(self) if text not in x[0]]
for x in a:
    top=os.path.basename(x)[:-3]; r=check.apart(120,[x],top,[],"clk=2"); print(top,"|",r[0],"|",r[1][:160],"|",r[2],"s",flush=True)
