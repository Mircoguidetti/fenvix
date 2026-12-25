"""fz.py GEN COUNT SEED [JOBS] : random circuits of tools/GEN.py; those not same/stop are saved in findings/fz/"""
import sys,os,random,importlib,collections,re,time
sys.path[:0]=[os.environ["FRONT"],"/tmp/rev_g14_b/tools"]; os.environ.setdefault("FRONT_PLAIN","all")
import check
from concurrent.futures import ThreadPoolExecutor
gen,cnt,seed=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); m=importlib.import_module(gen); D="/tmp/rev_g14_b/findings/fz"; os.makedirs(D,exist_ok=True); C=collections.Counter(); R=collections.Counter(); T0=time.time()
def one(x):
    name=f"{gen}_{x}"; t=m.make(name,random.Random(f"{gen}{x}")); f=f"{D}/{name}.sv"; open(f,"w").write(t); ck=t.split("\n")[0][4:].strip().split(" ")
    return x,f,*check.apart(60,[f],name,ck[1].split(",") if len(ck)>1 else [],ck[0])
with ThreadPoolExecutor(int(sys.argv[4]) if len(sys.argv)>4 else 2) as p:
    for x,f,o,d,sec in p.map(one,range(seed,seed+cnt)):
        C[o]+=1; k=re.sub(r"^\S*?:\d+:\d+:|\S*\d\S*","#",d)[:110] if o in("stop","no reference") else ""; R[o,k]+=bool(k)
        if o in("same","stop","no reference","two answers","partial") : 
            if o!="same" and (o not in("stop","no reference") or R[o,k]==1): print(x,o,d[:260],flush=True)
            else: os.remove(f)
        else: print("**",x,o,d[:500],f"{sec}s",flush=True)
        if sec>40: print("TIME",x,sec)
print(gen,seed,dict(C),f"{time.time()-T0:.0f}s"); print(*(f"  {n} {k}" for k,n in R.most_common(12) if n),sep="\n")
