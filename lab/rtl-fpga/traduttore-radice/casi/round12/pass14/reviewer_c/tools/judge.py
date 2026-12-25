"""judge.py GEN COUNT SEED : like fuzz.py, for our own generators"""
import sys, importlib, random, os
R="/tmp/rev_g14_c/"; F=R+"repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.path.insert(1,R+"tools"); sys.setrecursionlimit(20000)
import check, collections; from concurrent.futures import ThreadPoolExecutor
gen,count,seed=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); m=importlib.import_module(gen); c=collections.Counter(); os.makedirs(R+"findings/"+gen,exist_ok=True)
def one(s):
    n=f"case_{s}"; p=R+f"findings/{gen}/{n}.sv"; open(p,"w").write(m.make(n,random.Random(f"{gen}{s}"))); return s,p,*check.apart(90,[p],n)
with ThreadPoolExecutor(2) as pool:
    for s,p,o,d,t in pool.map(one,range(seed,seed+count)):
        c[o]+=1
        if o in ("same","stop"): os.remove(p)
        if o not in ("same","stop","two answers") or t>30: print(s,o,t,d[:500],flush=True)
print(gen,seed,dict(c))
