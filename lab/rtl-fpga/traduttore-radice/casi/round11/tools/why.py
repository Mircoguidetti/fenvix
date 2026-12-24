"""which combination each stopped circuit is (fuzz.py only prints one circuit for each reason: here all of them are done again, without Verilator's model)"""
import sys,re,os,tempfile,collections; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import fuzz,gen_moments as g,tree,netlist,check,shutil
from multiprocessing import Pool
def one(s):
    d=tempfile.mkdtemp(); f=d+f"/case_{s}.sv"; open(f,"w").write(fuzz.circuit(s,"moments")[2]); out=set()
    try:
        tree.verilator([f],f"case_{s}",d,()); t=tree.load(d); found,_=netlist.clocks_of(t)
        for c in check.periods(found):
            try: netlist.translate(t,c,lambda: tree.divisions([f],f"case_{s}",()))
            except tree.Stop as e: out.add(re.sub(r"case_\d+\.\w+","V",str(e)))
    except tree.Stop as e: out.add(str(e))
    except Exception as e: out.add("BROKEN "+repr(e)[:100])
    shutil.rmtree(d); return s,out
if __name__=="__main__":
    a,b=map(int,sys.argv[1].split("/")); S=range(a,len(g.ALL),b)
    with Pool(4) as p: R=p.map(one,S,8)
    c=collections.defaultdict(list)
    for s,o in R:
        for x in o: c[x[:150]].append((s,"/".join(g.ALL[s%len(g.ALL)])))
    print(len(R),"stopped",sum(bool(o) for _,o in R))
    for x,l in sorted(c.items(),key=lambda x:-len(x[1])): print(len(l),x); print("    "," ".join(f"{s}:{n}" for s,n in l[:int(sys.argv[2])]))
