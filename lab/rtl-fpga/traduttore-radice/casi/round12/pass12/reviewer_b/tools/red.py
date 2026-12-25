"""red.py FILE TOP TEXT: takes away lines (and outputs) as long as the translation still stops with TEXT"""
import sys,re,os,tempfile,shutil
F="/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import check,netlist,tree
f,top,want=sys.argv[1:4]
def stops(lines):
    d=tempfile.mkdtemp(); p=os.path.join(d,"x.sv"); open(p,"w").write("\n".join(lines))
    try:
        try: tree.verilator([p],top,d); t=tree.load(d,([p],top,())); netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0]); return False
        except tree.Stop as e: return want in str(e)
        except Exception: return False
    finally: shutil.rmtree(d)
L=[]
for l in open(f).read().split("\n"): L+=[x for x in re.split(r"(?<=;) (?=(?:always|assign v|wire|reg)\b)",l)] if not l.startswith("module") and "generate" not in l else [l]
print(stops(L)); go=True
while go:
    go=False
    for i in range(len(L)-1,-1,-1):
        M=L[:i]+L[i+1:]
        if stops(M): L=M; go=True
print("\n".join(L))
