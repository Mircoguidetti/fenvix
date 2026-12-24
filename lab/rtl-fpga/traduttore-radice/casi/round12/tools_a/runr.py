"""runr.py GEN COUNT SEED check|mine|both : random circuits of my generators"""
import sys,os,random,collections,re,importlib,time
sys.path[:0]=['/tmp/rev_g12_a/tools',os.environ.get('FRONT','/tmp/rev_g12_a/repo/lab/rtl-fpga/traduttore-radice/front')]
import jd, check
from concurrent.futures import ThreadPoolExecutor
gen,count,seed,mode=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]; jobs=int(sys.argv[5]) if len(sys.argv)>5 else 1; g=importlib.import_module(gen); limit=float(sys.argv[6]) if len(sys.argv)>6 else 500
D=f'/tmp/rev_g12_a/r_{gen}'; os.makedirs(D,exist_ok=True); t0=time.time()
def one(s):
    if time.time()-t0>limit: return s,[]
    n=f"{gen}_{s}"; text,ck=g.module(n,random.Random(f"{gen}{s}")); f=f"{D}/{n}.sv"; open(f,"w").write(f"//C {n} {ck}\n"+text); out=[]
    if mode in("check","both"): k,t,sec=check.apart(100,[f],n,[] ,ck); out.append(("check",k,t))
    if mode in("mine","both"): k,t=jd.apart(100,[f],n,jd.parse_clocks(ck),200); out.append(("mine",k,t))
    if all(o[1] in("same","stop") for o in out): os.remove(f)
    return s,out
c=collections.Counter(); why=collections.Counter()
with ThreadPoolExecutor(jobs) as p:
    for s,o in p.map(one,range(seed,seed+count)):
        for w,k,t in o:
            c[w,k]+=1; q=re.sub(r"\S*\d\S*","#",t)[:70]
            if k in("stop","noref","no reference"): why[k,q]+=1
            if k not in("same","stop","noref","no reference") : print(w,k,s,t[:420],flush=True)
for (k,q),n in why.most_common(14): print("WHY",n,k,q)
print("COUNT",gen,dict(c),f"seed {seed} {time.time()-t0:.0f}s")
