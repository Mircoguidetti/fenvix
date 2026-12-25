"""output o1 of case_268502200, where every model of Verilator is wrong, worked out by hand from the text of the circuit: from front/, python3 ../casi/round12/tools/hand.py"""
import sys,tempfile; sys.path[:0]=["."]; sys.setrecursionlimit(20000)
import tree,netlist,check,bench
f,top="../casi/round12/run12/case_268502200.sv","case_268502200"; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,()))
c,_=netlist.clocks_of(t); g=check.periods(c)[0]; fnx,net=netlist.translate(t,g); out={net.port(n):x for n,x in g.items()}
e=tempfile.mkdtemp(); tree.verilator([f],top,e,(),["-O0"],public=True); r=bench.Reference(e,net,fnx,out,check.CACHE)
M=0xffffffff; seen=[0,0,0]
import random
def hand(I,m,n):
    a,b,i,j,v,E=(I[k] for k in ("a","b","i","j","v","e")); neg=lambda x:-x&M; inv=lambda x:~x&M
    A=[(inv(neg(int(not n[j]))),32),(a&127,7),(inv(neg(n[i])),32),(E>>3&1,1)]
    in2=(((m[j] if a<b else E>>3&1)&M) if not n[j] else (int(a<b) if m[i]==m[j] else (M if a<b else 0)))
    B=[(a&3,2),(neg(int(a>77)),32),(m[i]&63,6),(in2&M,32)]
    def cat(L):
        r=0
        for x,w in L: r=r<<w|x
        return r
    return int(cat(A)>cat(B)),hex(cat(A)),hex(cat(B))
R=random.Random(4); r.start() if hasattr(r,"start") else None
names={net.names[v].split(".")[-1]:v for v in r.state}
for k in range(400):
    I={"a":R.getrandbits(8),"b":R.getrandbits(8),"i":R.getrandbits(2),"j":R.getrandbits(2),"v":R.getrandbits(1),"e":R.getrandbits(32)}
    r.send(**I); s=r.read_state(); m,n=list(s[names["m"]]),list(s[names["n"]]); V=r.read_outputs()["o1"]; h=hand(I,m,n); seen[0]+=1
    if V!=h[0]: seen[1]+=1; print(I,m,n,V,h) if seen[1]<3 else 0
    r.send(clk=1); r.send(clk=0)
print(seen)
r=bench.Reference(e,net,fnx,out,check.CACHE); old=r.read_outputs; cnt=[0,0]
def ro():
    x=dict(old()); s=r.read_state(); h=hand(r.now,list(s[names["m"]]),list(s[names["n"]]))[0]; cnt[0]+=1; cnt[1]+=h!=x["o1"]; x["o1"]=h; return x
r.read_outputs=ro
print("ours vs hand:",[y for s in (3,9,11,12) for y in bench.compare(r,net,fnx,s,300,set(),False)][:3],cnt)
