import sys,os; sys.path.insert(0,"."); sys.setrecursionlimit(20000); os.environ["FRONT_PLAIN"]="1"
import check,tree
from concurrent.futures import ThreadPoolExecutor
f,top=sys.argv[1:3]; old=tree.verilator
def new(files,top,folder,defines=(),options=(),passes=("V3LinkWith","V3Active","V3Sched","V3Cast"),public=True,*a,**k):
    if public is None: options=[*options,*EX]
    return old(files,top,folder,defines,options,passes,public,*a,**k)
import inspect; print(inspect.signature(old))
for m in (tree,check): 
    if hasattr(m,"verilator"): m.verilator=new
P=["","-fno-dfg","-fno-life","-fno-life-post","-fno-gate","-fno-const","-fno-merge-cond","-fno-split","-fno-table","-fno-reorder","-fno-expand","-fno-subst","-fno-acyc-simp","-fno-dedup","-fno-localize","-fno-reloop","-fno-inline","-fno-combine","-fno-dfg-peephole","-fno-const-bit-op-tree","-fno-assemble","-fno-case","-fno-func-opt","-fno-split -fno-reorder"]
for p in P:
    EX=p.split(); print(p or "(customer)", check.apart(100,[f],top)[0],flush=True)
