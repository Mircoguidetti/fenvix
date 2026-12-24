"""python3 -I st2.py new|old GEN FROM N OUT : status of the translation of each seed, with the notes"""
import sys,random,tempfile,importlib.util,re,shutil,json; B="/tmp/rev_g12p2_b/"; sys.path.insert(0,B+({"new":"tools","old":"old/tools","fix":"fix/tools"}[sys.argv[1]])); import jd,tree,netlist
gen,a,n,out=sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),sys.argv[5]; sys.path.append(B+"tools"); g=importlib.import_module(gen); r={}
for s in range(a,a+n):
    top=f"c{s}"; m=(g.make(random.Random(s),top) if hasattr(g,"make") else g.module(top,random.Random(s))); text,ck=m
    if isinstance(ck,str): ck=jd.parse_clocks(ck)
    d=tempfile.mkdtemp(); f=f"{d}/{top}.sv"; open(f,"w").write(text)
    try:
        tree.verilator([f],top,d); t=tree.load(d); x,k=netlist.translate(t,ck,lambda: tree.divisions([f],top)); r[s]=["ok",len(x.nodi),k.notes()]
    except tree.NoReference: r[s]=["noref"]
    except tree.Stop as e: r[s]=["stop",str(e)]
    except Exception as e: r[s]=["DIES",repr(e)[:200]]
    shutil.rmtree(d)
json.dump(r,open(out,"w"))
