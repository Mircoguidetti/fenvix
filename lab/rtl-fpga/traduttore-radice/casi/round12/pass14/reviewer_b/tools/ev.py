"""ev.py SEED N : N random expressions with mixed signs and widths; the value by the rules of IEEE 1800 (11.6-11.8), written here from the standard, against the model of Verilator. Prints the expressions that differ"""
import random,sys,subprocess,os,tempfile,shutil
seed,N=int(sys.argv[1]),int(sys.argv[2]); r=random.Random(seed); NV=60
V=[("a",8,0),("b",8,1),("c",5,1),("d",16,0),("e",32,1),("f",33,1),("g",64,0),("h",3,0),("k",70,1),("m",1,0),("n",32,0)]
ones=lambda w:(1<<w)-1
def sx(x,w,s): x&=ones(w); return x-(1<<w) if s and x>>(w-1) else x
# node: (text, selfwidth, signed, fn(W,S,env)->value of W bits)   context determined; self-determined evaluate with own w,s
def ext(x,w,s,W,S): return sx(x,w,S and s)&ones(W) if True else 0
def var(v): n,w,s=v; return (n,w,s,lambda W,S,E:sx(E[n],w,S)&ones(W))   # S is the sign of the whole context: extension follows it
def selfv(x,E): return sx(x[3](x[1],x[2],E),x[1],x[2])
def num():
    k=r.random()
    if k<.4: v=r.randrange(0,300); return (str(v),32,1,lambda W,S,E:v&ones(W))
    w=r.choice([1,3,8,12,33,65]); s=int(r.random()<.5); v=r.getrandbits(w); return (f"{w}'{'s' if s else ''}h{v:x}",w,s,lambda W,S,E:sx(v,w,S)&ones(W))
def ex(d=0):
    k=r.random()
    if d>3 or k<.22: return var(r.choice(V)) if r.random()<.8 else num()
    if k<.47:
        o=r.choice("+-*&|^/%+-"); x,y=ex(d+1),ex(d+1); w=max(x[1],y[1]); s=x[2]&y[2]
        def f(W,S,E):
            p,q=x[3](W,S,E),y[3](W,S,E); P,Q=sx(p,W,S),sx(q,W,S)
            if o in"/%":
                if Q==0: raise ZeroDivisionError
                z=abs(P)//abs(Q)*(1 if (P<0)==(Q<0) else -1); 
                if S and Q==-1 and P==-(1<<W-1): raise ZeroDivisionError
                return (z if o=="/" else P-z*Q)&ones(W)
            return {"+":P+Q,"-":P-Q,"*":P*Q,"&":p&q,"|":p|q,"^":p^q}[o]&ones(W)
        return (f"({x[0]} {o} {y[0]})",w,s,f)
    if k<.60:
        o=r.choice(["<<",">>",">>>","<<<",">>>"]); x,y=ex(d+1),ex(d+2 if r.random()<.5 else 4)
        def f(W,S,E):
            p=x[3](W,S,E); n=y[3](y[1],y[2],E)&ones(y[1])
            if o[0]=="<": return (p<<n)&ones(W) if n<W else 0
            return (sx(p,W,S and o==">>>")>>min(n,W+1))&ones(W)
        return (f"({x[0]} {o} {y[0]})",x[1],x[2],f)
    if k<.72:
        o=r.choice(["<",">","<=",">=","==","!="]); x,y=ex(d+1),ex(d+1); w=max(x[1],y[1]); s=x[2]&y[2]
        def f(W,S,E): P,Q=sx(x[3](w,s,E),w,s),sx(y[3](w,s,E),w,s); return int({"<":P<Q,">":P>Q,"<=":P<=Q,">=":P>=Q,"==":P==Q,"!=":P!=Q}[o])
        return (f"({x[0]} {o} {y[0]})",1,0,f)
    if k<.80:
        c,x,y=ex(d+1),ex(d+1),ex(d+1); return (f"({c[0]} ? {x[0]} : {y[0]})",max(x[1],y[1]),x[2]&y[2],lambda W,S,E:(x if selfv(c,E) else y)[3](W,S,E))
    if k<.85: o=r.choice("~-"); x=ex(d+1); return (f"({o}{x[0]})",x[1],x[2],lambda W,S,E:(~x[3](W,S,E) if o=="~" else -x[3](W,S,E))&ones(W))
    if k<.89: x=ex(d+1); s=r.randrange(2); return (f"${'' if s else 'un'}signed({x[0]})",x[1],s,lambda W,S,E:sx(x[3](x[1],x[2],E),x[1],S)&ones(W))
    if k<.93: x,y=ex(d+1),ex(d+1); w=x[1]+y[1]; return (f"{{{x[0]}, {y[0]}}}",w,0,lambda W,S,E:(x[3](x[1],x[2],E)&ones(x[1]))<<y[1]|y[3](y[1],y[2],E)&ones(y[1])) if w<200 else x
    if k<.97: n=r.choice([4,8,20,32,40,66]); x=ex(d+1); return (f"{n}'({x[0]})",n,x[2],lambda W,S,E:sx(sx(x[3](max(n,x[1]),x[2],E),max(n,x[1]),x[2])&ones(n),n,S)&ones(W))
    o=r.choice("&|^!"); x=ex(d+1)
    def f(W,S,E): v=x[3](x[1],x[2],E)&ones(x[1]); return int({"&":v==ones(x[1]),"|":v!=0,"^":bin(v).count("1")&1,"!":v==0}[o])
    return (f"({o}{x[0]})",1,0,f)
X=[]
while len(X)<N:
    e=ex(); w=r.choice([1,8,16,32,33,64,65,90])
    if e[1]<200: X.append((e,w,r.randrange(2)))
def val(e,w,E): W=max(w,e[1]); return e[3](W,e[2],E)&ones(w)
D=tempfile.mkdtemp(); 
dump="".join(f" assign o[{i}] = 96'(z{i});" for i in range(N))
sv="module t_ev(input clk, "+", ".join(f"input {'signed ' if s else ''}[{w-1}:0] {n}" for n,w,s in V)+f", output [{N-1}:0][95:0] o);\n"+"\n".join(f" wire [{w-1}:0] z{i}; assign z{i} = {e[0]}; assign o[{i}] = 96'(z{i});" for i,(e,w,_) in enumerate(X))+"\nendmodule\n"
open(D+"/t.sv","w").write(sv); open(f"/tmp/rev_g14_b/findings/ev/ev_{seed}.sv","w").write(sv)
S=[]; 
for _ in range(NV): S.append({n:r.choice([r.getrandbits(w),r.getrandbits(w),0,1,ones(w),1<<w-1,(1<<w-1)-1 if w>1 else 0,r.getrandbits(w)&r.getrandbits(w)]) for n,w,s in V})
def setv(n,w,v): return f"t->{n}={v}ull;" if w<=64 else "".join(f"t->{n}[{i}]={v>>32*i&ones(32)}u;" for i in range((w+31)//32))
c='#include "Vt_ev.h"\n#include <cstdio>\nint main(){auto t=new Vt_ev;'+"".join("".join(setv(n,w,E[n]) for n,w,_ in V)+"t->eval();p(t);" for E in S)+"}"
c=c.replace("int main",f'static void p(Vt_ev*t){{for(int i=0;i<{N*3};i++)printf("%08x",t->o[{N*3-1}-i]);puts("");}}\nint main')
open(D+"/m.cpp","w").write(c)
res=None
for opt in ([],["-O0"]):
    q=subprocess.run(["verilator","--cc","--exe","--top-module","t_ev","--prefix","Vt_ev","--build","--x-initial","0","--x-assign","0","--no-timing","-Wno-fatal","-Wno-lint","-Wno-style",*opt,"-MAKEFLAGS","OPT_GLOBAL=-O0 OPT_FAST=-O0 OPT_SLOW=-O0","-Mdir",D+"/o","-o","x",D+"/t.sv",D+"/m.cpp"],capture_output=True,text=True)
    if q.returncode: print(q.stderr[-800:]); sys.exit()
    out=subprocess.run([D+"/o/x"],capture_output=True,text=True).stdout.split(); bad={}; shutil.rmtree(D+"/o"); nd=0
    for E,l in zip(S,out):
        for i,(e,w,_) in enumerate(X):
            y=int(l[24*(N-1-i):24*(N-i)],16)
            try: z=val(e,w,E)
            except ZeroDivisionError: nd+=1; continue
            if y!=z: bad.setdefault(i,(E,z,y))
    print(seed,opt,"different",len(bad),"of",N,"| skipped",nd)
    for i,(E,z,y) in sorted(bad.items(),key=lambda x:len(X[x[0]][0][0]))[:4]: print("  ",i,X[i][1],"bits:",X[i][0][0][:300],"| standard",hex(z),"Verilator",hex(y),{n:hex(v) for n,v in E.items() if n in X[i][0][0]})
shutil.rmtree(D)
