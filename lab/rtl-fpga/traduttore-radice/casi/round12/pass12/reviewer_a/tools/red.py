import sys, os
A="/tmp/rev_g12p12_a"; sys.path[:0]=[os.environ.get("T",A+"/repo")+"/lab/rtl-fpga/traduttore-radice/front"]; os.environ["FRONT_PLAIN"]="all"
import check, time
f, top, want = sys.argv[1:4]; L=open(f).read().split("\n"); end=time.time()+90
def bad(L):
    p=A+"/tmp/red.sv"; open(p,"w").write("\n".join(L)); return check.apart(30,[p],top,[],"clk=2")[0]==want
ch=True
while ch and time.time()<end:
    ch=False
    for i in range(len(L)-1,0,-1):
        if time.time()>end: break
        if not L[i].strip() or L[i].startswith("endmodule"): continue
        M=L[:i]+L[i+1:]
        if bad(M): L=M; ch=True
print("\n".join(L))
