"""fsim.py FILE  : for every module t_x with a comment //SIM steps -> OUT,OUT prints the outputs, versions customer and -O0"""
import functools; print=functools.partial(print,flush=True)
import subprocess,sys,os,tempfile,shutil,re
INC=os.environ["FNX_STRUMENTI"]+"/inst/share/verilator/include"; L="/tmp/rev_g15_b/tmp/rt"
def sh(c): 
    r=subprocess.run(c,capture_output=True,text=True)
    return r
if not os.path.exists(L+"/v.o"):
    os.makedirs(L,exist_ok=True)
    for a,b in (("verilated","v"),("verilated_threads","t")): print(sh(["g++","-std=c++20","-O1","-I"+INC,"-I"+INC+"/vltstd","-DVM_TRACE=0","-DVM_COVERAGE=0","-c",INC+f"/{a}.cpp","-o",L+f"/{b}.o"]).stderr[-300:])
def sim(f,top,steps,outs,V=(("customer",[]),("-O0",["-O0"]))):
    res=[]
    for name,opt in V:
        d=tempfile.mkdtemp()
        r=sh([os.environ["FNX_STRUMENTI"]+"/inst/bin/verilator","--cc","--x-initial","0","--x-assign","0","--no-timing","-Wno-fatal","-Wno-lint","-Wno-style",*opt,"--top-module",top,"--prefix","Vt","-Mdir",d+"/o",f])
        if r.returncode: res.append((name,r.stderr[:300])); continue
        def set_(a):
            k,v=a.split("="); v=int(v,0); return f"st(t->{k},{v&(1<<64)-1}ull,{v>>64&(1<<64)-1}ull);"
        body="".join("".join(set_(a) for a in s.split(",") if a)+"t->eval();"+"".join(f'printf("{o}=");pr(t->{o});' for o in outs.split(","))+'printf("| ");\n' for s in steps.split(";"))
        open(d+"/m.cpp","w").write('#include "Vt.h"\n#include <cstdio>\ntemplate<class T>void st(T&x,unsigned long long v,unsigned long long h){if constexpr(std::is_integral_v<T>)x=(T)v;else{for(int i=0;i<(int)(sizeof(x)/4);i++)x[i]=i<2?v>>32*i:i<4?h>>32*(i-2):0;}}\ntemplate<class T>void pr(const T&x){if constexpr(std::is_integral_v<T>)printf("%llx ",(unsigned long long)x);else{for(int i=sizeof(x)/4-1;i>=0;i--)printf("%08x",(unsigned)x[i]);printf(" ");}}\ndouble sc_time_stamp(){return 0;}\nint main(){auto*t=new Vt;'+body+'puts("");}')
        src=[d+"/o/"+x for x in os.listdir(d+"/o") if x.endswith(".cpp")]
        r=sh(["g++","-std=c++20","-O0","-w","-I"+INC,"-I"+INC+"/vltstd","-I"+d+"/o",*src,d+"/m.cpp",L+"/v.o",L+"/t.o","-lpthread","-latomic","-o",d+"/x"])
        res.append((name,r.stderr[-400:] if r.returncode else sh(["timeout","10",d+"/x"]).stdout.strip())); shutil.rmtree(d)
    return res
if __name__=="__main__":
    only=sys.argv[2:]
    for f in sys.argv[1:2]:
        for m in re.finditer(r"^module\s+(t_\w+).*?//SIM (.*?) -> (\S+)",open(f).read(),re.M|re.S):
            if only and m[1] not in only: continue
            x=sim(os.path.abspath(f),m[1],m[2].strip(),m[3]); print("==",m[1]); 
            if len({v for _,v in x})==1: print("  all  ",x[0][1])
            else: [print("  ",*v) for v in x]
