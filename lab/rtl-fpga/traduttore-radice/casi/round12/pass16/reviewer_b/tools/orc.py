"""orc.py COUNT SEED: Verilator's outputs against the evaluator of w16b"""
import sys,os,random,subprocess,tempfile,shutil,glob
sys.path.insert(0,"/tmp/rev_g16_b/repo/lab/rtl-fpga/traduttore-radice/casi/round12/generators"); import w16b
R="/tmp/rev_g16_b/tmp/rt"; root=subprocess.run(["verilator","--getenv","VERILATOR_ROOT"],capture_output=True,text=True).stdout.strip(); I=[f"-I{root}/include",f"-I{root}/include/vltstd"]; F=["-O0","-std=c++20","-fcoroutines","-DVERILATOR=1","-DVM_COVERAGE=0","-DVM_SC=0","-DVM_TRACE=0","-DVM_TIMING=1"]
def words(w): return (w+31)//32
bad=ok=0
for s in range(int(sys.argv[2]),int(sys.argv[2])+int(sys.argv[1])):
    n=f"case_{s}"; g,t=w16b.build(n,random.Random(f"w16b{s}")); r=random.Random(s); d=tempfile.mkdtemp(); f=d+"/t.sv"; open(f,"w").write(t); C=[]; want=[]
    for _ in range(60):
        m={x:r.choice([0,M:=w16b.M(g.v[x][0]),1<<g.v[x][0]-1,1,r.getrandbits(g.v[x][0]),r.getrandbits(g.v[x][0])]) for x in g.i}
        for x in g.i: C.append("".join(f"t->{x}[{k}]={m[x]>>32*k&0xffffffff}u;" for k in range(words(g.v[x][0]))) if g.v[x][0]>64 else f"t->{x}={m[x]}ull;")
        for x in g.t: m[x]=0
        g.run(g.b,m); C.append("t->clk=0;t->eval();t->clk=1;t->eval();"); want.append((m.get("_x",0),[m[x] for x in g.t]))
        for x in g.t: C.append("".join(f'printf("%08x",t->o{x}[{k}]);' for k in reversed(range(words(g.v[x][0]))))+'printf(" ");' if g.v[x][0]>64 else f'printf("%llx ",(unsigned long long)t->o{x});')
        C.append('puts("");')
    q=subprocess.run(["verilator","--cc","--x-initial","0","--x-assign","0","--no-timing","-Wno-fatal","-Wno-lint","-Wno-style","--top-module",n,"--prefix","Vt","-Mdir",d,f],capture_output=True,text=True)
    if q.returncode: print(s,"VERILATOR",next((l for l in q.stderr.splitlines() if "%Error" in l),"")[:200]); continue
    open(d+"/m.cpp","w").write('#include "Vt.h"\n#include <cstdio>\nint main(){auto*t=new Vt;'+"\n".join(C)+"}")
    q=subprocess.run(["g++",*F,*I,"-I"+d,*glob.glob(d+"/*.cpp"),*glob.glob(R+"/*.o"),"-pthread","-o",d+"/x"],capture_output=True,text=True)
    if q.returncode: print(s,"CXX",q.stderr[:300]); continue
    got=[[int(y,16) for y in l.split()] for l in subprocess.run([d+"/x"],capture_output=True,text=True).stdout.splitlines()]; e=[(k,a,b) for k,(a,(x,b)) in enumerate(zip(got,want)) if not x and a!=b]
    if e: bad+=1; print("DIFF",s,len(e),"of",sum(not x for x,_ in want),e[0],flush=True)
    else: ok+=sum(not x for x,_ in want)>0
    shutil.rmtree(d)
print("ok",ok,"bad",bad)
