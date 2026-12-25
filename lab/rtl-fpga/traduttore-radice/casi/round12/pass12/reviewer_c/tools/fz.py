"""fz.py GEN COUNT SEED [JOBS]: random circuits of tools/gens.py through check.apart; what is not `same` is kept in findings/fz/"""
import sys,os,random,collections,time,re
from concurrent.futures import ThreadPoolExecutor
R="/tmp/rev_g12p12_c"; sys.path[:0]=[os.environ.get("FR") or R+"/repo/lab/rtl-fpga/traduttore-radice/front", R+"/tools"]
import check, gens
g,n,s=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); limit=float(os.environ.get("SECS","90")); t0=time.time(); os.makedirs(R+"/findings/fz",exist_ok=True); tot=collections.Counter(); why=collections.Counter()
def one(k):
    if time.time()-t0>limit: return k,"notrun","",0
    f=f"{R}/tmp/{g}_{k}.sv"; open(f,"w").write(getattr(gens,g)(f"{g}_{k}",random.Random(f"{g}{k}"))); r=check.apart(60,[f],f"{g}_{k}",[],"clk=2")
    if r[0] in ("same","stop"): os.remove(f)
    else: os.replace(f,f"{R}/findings/fz/{g}_{k}.sv")
    return k,*r
with ThreadPoolExecutor(int(sys.argv[4]) if len(sys.argv)>4 else 1) as p:
    for k,o,t,sec in p.map(one,range(s,s+n)):
        tot[o]+=1
        if o=="stop": why[re.sub(r"\d+","#",t)[:110]]+=1
        elif o in("two answers","partial"): why[o+" "+re.sub(r"\d+","#",(re.findall(r"NOTE [^;]{0,60}",t)or["-"])[0])]+=1
        elif o not in("same","notrun"): print("CASE",g,k,o,t[:400],sec,flush=True)
print(g,dict(tot),f"{time.time()-t0:.0f}s"); [print("  ",n,w) for w,n in why.most_common(8)]
