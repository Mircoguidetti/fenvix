"""the registers of two circuits where every model of Verilator is wrong, worked out by hand from the text of the circuit: from front/, python3 ../casi/round12/tools/hand2.py"""
import sys,tempfile,random; sys.path[:0]=["."]; sys.setrecursionlimit(20000)
import tree,netlist,check,bench
M=0xffffffff; neg=lambda x:-x&M; inv=lambda x:~x&M
def cat(*L):
    r=0
    for x,w in L: assert 0<=x<1<<w,(x,w); r=r<<w|x
    return r
def h427(I,m,n):
    a,b,i,j,v,e=(I[k] for k in "abijve"); lt=int(a<b)
    x=cat((v,1),(neg(neg(neg(n[i]))),32),(lt|neg(v if n[i] else (M if a==b else 0)),63))
    y=cat(((int(a>77)+inv(M if n[i] else 0)&M)^(e<<2&M),33),(int(not n[j]),32),(m[i],31)); return x^y
def h029(I,m,n):
    a,b,i,j,v,e=(I[k] for k in "abijve")
    x=cat((m[j],18),(neg(inv(e)),32),(b,22)); y=cat((b&31,5),(neg(int(a>77))-(m[j]|m[i])&M,32),(v|(neg(m[0])^(1<<35)-1),35)); return x^y
for top,reg,hand in (("case_268500427","o1",h427),("case_268502029","o0",h029)):
    f=f"../casi/round12/run12/{top}.sv"; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,()))
    c,_=netlist.clocks_of(t); g=check.periods(c)[0]; fnx,net=netlist.translate(t,g); out={net.port(n):x for n,x in g.items()}
    e=tempfile.mkdtemp(); tree.verilator([f],top,e,(),["-O0"],public=True); r=bench.Reference(e,net,fnx,out,check.CACHE)
    R=random.Random(4); names={net.names[v].split(".")[-1]:v for v in r.state}; cnt=[0,0,0]; prev=None
    # ours against the hand: the reference gives the hand's value for this register
    raw=r.read_state; Q=names[reg]; first=r.start; put=r.write_state; pend=[0]
    def old():
        inside[0]=1; x=raw(); inside[0]=0; return x
    def rs():
        s=dict(old()); z=s[Q]; s[Q]=[pend[0]] if isinstance(z,list) else pend[0]; return s
    one=lambda z: z[0] if isinstance(z,list) else z
    def st(): x=first(); pend[0]=one(old()[Q]); return x
    inside=[0]
    def ws(v):
        if not inside[0]: pend[0]=one(v[Q])
        return put(v)
    send=r.send
    def sd(**k):
        I={**r.now,**k} if hasattr(r,"now") else {}; edge=k.get("clk")==1 and r.now.get("clk",0)==0
        if edge: s=old(); pend[0]=hand(I,list(s[names["m"]]),list(s[names["n"]])); cnt[0]+=1
        x=send(**k)
        if edge: cnt[1]+=one(old()[Q])!=pend[0]
        return x
    r.read_state=rs; r.send=sd; r.start=st; r.write_state=ws
    L=[y for sd0 in (3,9,11,12) for y in bench.compare(r,net,fnx,sd0,300,set(),False)]
    G=[y for y in L if y[1]=="register" and y[2].endswith("."+reg)]; print(top,"edges",cnt[0],"Verilator -O0 != hand",cnt[1],"| register",reg,"ours != hand",len(G),[(y[0],hex(y[3]),hex(y[4])) for y in G[:4]],"| other registers",len([y for y in L if y[1]=="register" and y not in G]))
