"""fsim.py FILE TOP STEPS OUTS [MODELS]: like sim.py, with a runtime compiled once"""
import subprocess,sys,os,tempfile,shutil,glob
f,top,steps,outs=sys.argv[1:5]; which=(sys.argv[5] if len(sys.argv)>5 else "customer").split(",")
R="/tmp/rev_g16_b/tmp/rt"; root=subprocess.run(["verilator","--getenv","VERILATOR_ROOT"],capture_output=True,text=True).stdout.strip(); I=[f"-I{root}/include",f"-I{root}/include/vltstd"]
F=["-O0","-std=c++20","-fcoroutines","-DVERILATOR=1","-DVM_COVERAGE=0","-DVM_SC=0","-DVM_TRACE=0","-DVM_TIMING=1"]
if not os.path.exists(R+"/ok"):
    os.makedirs(R,exist_ok=True)
    for x in ("verilated","verilated_threads","verilated_dpi","verilated_timing"): subprocess.run(["g++",*F,*I,"-c",f"{root}/include/{x}.cpp","-o",f"{R}/{x}.o"],check=True)
    open(R+"/ok","w")
V={"customer":[],"-O0":["-O0"],"-O3":["-O3"],"public":["--public-flat-rw","-fno-life-post"]}
for name in which:
    d=tempfile.mkdtemp(); T="--timing" if os.environ.get("TIMING") else "--no-timing"
    r=subprocess.run(["verilator","--cc","--x-initial","0","--x-assign","0",T,"-Wno-fatal","-Wno-lint","-Wno-style",*V[name],"--top-module",top,"--prefix","Vt","-Mdir",d,os.path.abspath(f)],capture_output=True,text=True)
    if r.returncode: print(name,r.stderr[-700:]); continue
    body="".join("".join(f"t->{a.split('=')[0]}={a.split('=')[1]};" for a in s.split(",") if a)+"t->eval();"+"".join(f'printf("{o}=%llx ",(unsigned long long)t->{o});' for o in outs.split(","))+'printf("| ");\n' for s in steps.split(";"))
    open(d+"/m.cpp","w").write(f'#include "Vt.h"\n#include <cstdio>\nint main(){{auto*t=new Vt;{body}puts("");}}')
    r=subprocess.run(["g++",*F,*I,"-I"+d,*glob.glob(d+"/*.cpp"),*glob.glob(R+"/*.o"),"-pthread","-o",d+"/x"],capture_output=True,text=True)
    if r.returncode: print(name,r.stderr[-700:]); continue
    print(f"{name:9}",subprocess.run([d+"/x"],capture_output=True,text=True).stdout.strip()); shutil.rmtree(d)
