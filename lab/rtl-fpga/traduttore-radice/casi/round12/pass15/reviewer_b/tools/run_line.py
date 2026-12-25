import sys,os,collections; sys.path.insert(0,"/tmp/rev_g15_b/tools"); import g_line; sys.path.insert(0,os.environ["FRONT"]); os.environ["FRONT_PLAIN"]="all"; import check
s0,n=int(sys.argv[1]),int(sys.argv[2]); D="/tmp/rev_g15_b/findings/line"; os.makedirs(D,exist_ok=True); C=collections.Counter(); log=open(f"{D}/{s0}.log","a")
def j(s,line):
    t=g_line.text(s,line); p=f"{D}/case_{s}{'' if line else '_plain'}.sv"; open(p,"w").write(t); c=t.partition("\n")[0][4:].strip() if t.startswith("//C ") else None; c,_,r=c.partition(" ") if c else (None,None,"")
    x=check.apart(100,[p],f"case_{s}",r.split() if c else None,c); return p,x
for s in range(s0,s0+n):
    p,(o,d,t)=j(s,True); C[g_line.kind(s),o]+=1
    if o in ("same","two answers","partial","no reference"): os.remove(p); print(s,g_line.kind(s),o,t,file=log,flush=True); continue
    q,(o2,d2,_)=j(s,False); print(s,g_line.kind(s),o,"| plain:",o2,"|",d[:300],"|",d2[:200],file=log,flush=True)
    if o==o2: os.remove(p); os.remove(q)
print(dict(C),file=log,flush=True)
