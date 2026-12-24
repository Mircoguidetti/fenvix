import sys; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F)
import tree,tempfile
d=tempfile.mkdtemp(); tree.verilator([sys.argv[1]],sys.argv[2],d,()); t=tree.load(d)
def show(n,k=0):
    print("  "*k+n["type"],n.get("name",""))
    for v in n.values():
        if isinstance(v,list):
            for x in v:
                if isinstance(x,dict): show(x,k+1)
for a in t.active: show(a)
