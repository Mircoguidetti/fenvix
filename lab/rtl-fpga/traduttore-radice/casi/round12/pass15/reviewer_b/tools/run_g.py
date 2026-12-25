"""run_g.py GENERATOR SEED N [JOBS] : judge random circuits; keep those that are not same/stop"""
import sys,os,importlib.util,collections
from concurrent.futures import ThreadPoolExecutor
sys.path.insert(0,os.environ["FRONT"]); os.environ.setdefault("FRONT_PLAIN","all"); import check
g=sys.argv[1]; s0,n=int(sys.argv[2]),int(sys.argv[3]); J=int(sys.argv[4]) if len(sys.argv)>4 else 1
sp=importlib.util.spec_from_file_location(g,f"/tmp/rev_g15_b/tools/{g}.py"); m=importlib.util.module_from_spec(sp); sp.loader.exec_module(m)
D=f"/tmp/rev_g15_b/findings/fz"; os.makedirs(D,exist_ok=True); C=collections.Counter(); log=open(f"{D}/{g}_{s0}.log","a")
def one(s):
    p=f"{D}/{g}_{s}.sv"; open(p,"w").write(m.text(s)); top=getattr(m,"TOP","t")
    o,d,t=check.apart(100,[p],top); C[o]+=1
    print(s,o,t,d[:900] if o not in("same","partial") else "",file=log,flush=True)
    if o in("same","partial","stop","no reference","two answers"): os.remove(p)
with ThreadPoolExecutor(J) as p: list(p.map(one,range(s0,s0+n)))
print(g,s0,n,dict(C),file=log,flush=True)
