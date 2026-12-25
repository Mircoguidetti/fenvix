"""fz.py GENERATOR SEED COUNT [SECONDS]: circuits of a generator of tools/ through the judge, two at a time; what is not `same` or `stop` is kept in findings/fz_GEN"""
import sys,os,random,time,importlib,re,collections
from concurrent.futures import ThreadPoolExecutor
F="/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path[:0]=[F,"/tmp/rev_g12p12_b/tools"]; sys.setrecursionlimit(20000)
import check
g=importlib.import_module(sys.argv[1]); s0,n=int(sys.argv[2]),int(sys.argv[3]); end=time.time()+float(sys.argv[4] if len(sys.argv)>4 else 95)
D=f"/tmp/rev_g12p12_b/findings/fz_{sys.argv[1]}"; os.makedirs(D,exist_ok=True); tot=collections.Counter(); why=collections.Counter()
def one(k):
    if time.time()>end: return None
    f=f"{D}/c_{k}.sv"; t=g.module(f"c_{k}",random.Random(k)); open(f,"w").write(t); m=re.match(r"//C (\S+)",t)
    return k,f,check.apart(60,[f],f"c_{k}",None,m and m[1])
with ThreadPoolExecutor(2) as p:
    for x in p.map(one,range(s0,s0+n)):
        if not x: continue
        k,f,r=x; tot[r[0]]+=1
        if r[0]=="stop": w=re.sub(r"^\S+:|\d+","#",r[1])[:110]; why[w]+=1
        if r[0]=="no reference": why["NR "+re.sub(r"^\S+","",r[1])[:110]]+=1
        if r[0] not in ("same","stop","no reference","partial") or r[2]>40 or r[0]=="stop" and why[w]==1: print(k,r[0],r[2],r[1][:900],flush=True)
        else: os.remove(f)
print(dict(tot)); print(*why.most_common(12),sep="\n")
