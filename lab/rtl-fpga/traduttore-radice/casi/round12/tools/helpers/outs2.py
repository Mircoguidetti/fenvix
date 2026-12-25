import sys,os,hashlib,re
sys.path[:0]=[sys.argv[1], os.environ.get("FENVIX","/home/claude/fenvix")+"/lab/rtl-fpga/traduttore-radice/casi/a-caso"]
sys.setrecursionlimit(20000)
import check,netlist,tree,tempfile,shutil
from concurrent.futures import ProcessPoolExecutor
C=os.environ.get("FENVIX","/home/claude/fenvix")+"/lab/rtl-fpga/traduttore-radice/casi/"
def one(l):
    f,top,_,clock,defines,_=l.split("\t"); d=tempfile.mkdtemp()
    fs=[os.path.abspath(C+x) for x in f.split(",")]; df=[x for x in defines.split("|") if x]
    try:
        o=d+"/v"; os.mkdir(o); tree.verilator(fs,top,o,df); t=tree.load(o); h=[]
        for g in [check.clocks(clock)] if clock else check.periods(netlist.clocks_of(t)[0]):
            r=netlist.translate(t,g,lambda: tree.divisions(fs,top,df),False,True); h.append(hashlib.md5(repr(r[0]).encode()).hexdigest() if not hasattr(r[0],"nodes") else str(len(r[0].nodes)))
        e="ok "+" | ".join(sorted({re.sub(r"[:(,].*","",x)[:60] for x in r[1].notes()}))
    except tree.Stop as x: e="stop "+str(x).replace("\n"," ")[:150]
    except tree.NoReference: e="noref"
    except Exception as x: e="broken "+repr(x)[:120]
    finally: shutil.rmtree(d,ignore_errors=True)
    return f+"\t"+top+"\t"+e
if __name__=="__main__":
    L=[l.rstrip("\n") for l in open(C+"known.tsv") if l[0]!="#"]
    with ProcessPoolExecutor(4) as p:
        for x in p.map(one,L,chunksize=8): print(x)
