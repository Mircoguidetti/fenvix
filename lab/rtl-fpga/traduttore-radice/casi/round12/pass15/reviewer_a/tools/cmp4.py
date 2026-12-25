"""cmp4.py FILE N : same random inputs (each stays with prob .7) through 4 Verilators; prints first ticks where outputs differ. Inputs: all 1..N-bit input ports but clk, given as name:width,..."""
import subprocess,sys,os,tempfile,shutil,random
f=os.path.abspath(sys.argv[1]); ins=[x.split(":") for x in sys.argv[2].split(",")]; outs=sys.argv[3].split(","); n=int(sys.argv[4]) if len(sys.argv)>4 else 200
r=random.Random(5); body=""; cur={k:0 for k,_ in ins}; rows=[]
for t in range(n):
    for k,w in ins:
        if r.random()<.4: cur[k]=r.getrandbits(int(w))
    rows.append(dict(cur)); body+="".join(f"t->{k}={v};" for k,v in cur.items())+"t->clk=0;t->eval();"+"".join(f'printf("%llx ",(unsigned long long)t->{o});' for o in outs)+'printf("|");t->clk=1;t->eval();'+"".join(f'printf("%llx ",(unsigned long long)t->{o});' for o in outs)+'puts("");\n'
res={}
for name,opt in [("customer",[]),("-O0",["-O0"]),("-O3",["-O3"]),("public",["--public-flat-rw","-fno-life-post"]),("public-O0",["--public-flat-rw","-O0"])]:
    d=tempfile.mkdtemp(); open(d+"/m.cpp","w").write('#include "Vt.h"\n#include <cstdio>\nint main(){auto*t=new Vt;'+body+'}')
    q=subprocess.run(["verilator","--cc","--exe","--build","--x-initial","0","--x-assign","0","--no-timing","-Wno-fatal","-Wno-lint","-Wno-style",*opt,"--top-module","t","--prefix","Vt","-MAKEFLAGS","OPT_GLOBAL=-O0 OPT_FAST=-O0 OPT_SLOW=-O0","-Mdir",d+"/o","-o","x",f,d+"/m.cpp"],capture_output=True,text=True)
    res[name]=subprocess.run([d+"/o/x"],capture_output=True,text=True).stdout.split("\n") if not q.returncode else print(name,q.stderr[-400:]); shutil.rmtree(d)
k=0
for t in range(n):
    v={m:x[t] for m,x in res.items() if x}
    if len(set(v.values()))>1 and k<int(os.environ.get("K",3)): k+=1; print("tick",t,"before",rows[t-1],"now",rows[t],v)
if not k: print("all the same")
