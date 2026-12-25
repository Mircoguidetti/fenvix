import sys,tempfile,os
sys.path.insert(0,"/tmp/rev_g16_c/repo/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000)
import tree
for f in sys.argv[1:]:
    f=os.path.abspath(f); top=os.path.basename(f)[:-3]; d=tempfile.mkdtemp()
    tree.verilator([f],top,d); t=tree.load(d,([f],top,())); t.doubts(); p=t.plain
    k=lambda t:[x["loc"] for x in t.at.values() if x["type"].startswith("DIV")]
    print(top,"usual",k(t),"O0",k(p) if p else None)
