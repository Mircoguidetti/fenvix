"""runp.py GENERATOR COUNT SEED [limit]: circuits of the project's generators in MY judge (4 variants, also -O0)"""
import sys,os,re,collections,time
sys.path[:0]=['/tmp/rev_g12_a/tools','/tmp/rev_g12_a/repo/lab/rtl-fpga/traduttore-radice/front']
import jd, fuzz
kind,count,seed=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]); limit=float(sys.argv[4]); D=f'/tmp/rev_g12_a/r_p_{kind}'; os.makedirs(D,exist_ok=True); t0=time.time(); c=collections.Counter(); why=collections.Counter()
for s in range(seed,seed+count):
    if time.time()-t0>limit: break
    k,n,text=fuzz.circuit(s,kind); f=f"{D}/{n}.sv"; open(f,"w").write(text); m=text.partition("\n")[0]
    ck=m[4:].strip() if m.startswith("//C ") else None
    o,t=jd.apart(100,[f],n,jd.parse_clocks(ck) if ck else {},200,(1,2,3),(),ck is None); c[o]+=1
    if o in("same","stop","noref"): os.remove(f)
    else: print(o,s,t[:500],flush=True)
    if o in("stop","noref"): why[re.sub(r"\S*\d\S*","#",t)[:60]]+=1
print("COUNT",kind,dict(c),f"seed {seed} {time.time()-t0:.0f}s",why.most_common(4))
