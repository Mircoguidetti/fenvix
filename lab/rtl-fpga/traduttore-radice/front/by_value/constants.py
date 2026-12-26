"""Expressions of numbers at random, in all the places where the language asks for a number, with the right value worked out here by the rules of the standard (IEEE 1800, 11.6 and 11.8), not by Verilator. 60 circuits for each
seed; those that are not right are made again by themselves, to see if they have a note. Written by a reviewer of the 24th reading.    constants.py FIRST LAST [-v] ; J: processes; EXTRA=1: also packed arrays and structs"""
import os,sys,re,random,tempfile,shutil,signal
sys.path[:0]=[os.path.dirname(os.path.abspath(__file__)),os.path.dirname(os.path.dirname(os.path.abspath(__file__)))]; sys.setrecursionlimit(20000)
import netlist, tree, check, other_simulator as o
from concurrent.futures import ProcessPoolExecutor
M=lambda w:(1<<w)-1
S=lambda x,w:x-(1<<w) if x>>(w-1)&1 else x
class X(Exception): pass
class E:
    """text, width, signed, ev(w,s)->bits on w bits, in a context of width w and sign s"""
    def __init__(s,t,w,sg,ev): s.t,s.w,s.s,s.ev=t,w,sg,ev
    def self(s): return s.ev(s.w,s.s)
    def num(s): x=s.self(); return S(x,s.w) if s.s else x
def leaf_ev(v,w0,s0): return lambda w,s:(S(v,w0) if s else v)&M(w)   # extension uses the sign of the context
def lit(r,w,s,v):
    k=r.randrange(4); z="s"*s
    return f"{w}'{z}h{v:x}" if k<2 else f"{w}'{z}d{v}" if k==2 or w>40 else f"{w}'{z}b{v:b}"
W=[1,2,3,4,7,8,9,16,17,31,32,33,40,63,64,65,70,96,100,128]
def value(r,w): return r.choice([r.getrandbits(w),r.getrandbits(w),M(w),1<<w-1,r.getrandbits(min(w,4)),M(w)^r.getrandbits(min(w,3)),0,1])&M(w)
def leaf(r,names,small=False):
    if names and r.random()<.6: n,w,s,v=r.choice(names); return E(n,w,s,leaf_ev(v,w,s))
    if r.random()<.25: v=r.choice([0,1,2,3,5,7,8,15,31,33,100,255,65536,2**31-1]); return E(str(v),32,True,leaf_ev(v,32,True))
    w=r.choice(W[:12] if small else W); s=r.random()<.45; v=value(r,w); return E(lit(r,w,s,v),w,s,leaf_ev(v,w,s))
def gen(r,d,names):
    g=lambda k=1:gen(r,d-k,names)
    if d<=0: return leaf(r,names)
    k=r.randrange(22)
    if EXTRA and r.random()<.35: return extra(r,d,names)
    if k<2: return leaf(r,names)
    if k<8:
        op=r.choice("+-*&|^+-*/%"); a,b=g(),g(); w=max(a.w,b.w); s=a.s and b.s
        def ev(W_,s_,a=a,b=b,op=op):
            x,y=a.ev(W_,s_),b.ev(W_,s_)
            if op in "/%":
                if y==0: raise X
                p,q=(S(x,W_),S(y,W_)) if s_ else (x,y)
                if s_ and q==-1 and p==-(1<<W_-1): raise X   # known case
                z=abs(p)//abs(q); z=-z if (p<0)!=(q<0) else z; return (z if op=="/" else p-z*q)&M(W_)
            return {"+":x+y,"-":x-y,"*":x*y,"&":x&y,"|":x|y,"^":x^y}[op]&M(W_)
        return E(f"({a.t} {op} {b.t})",w,s,ev)
    if k<11:
        op=r.choice(["<<",">>",">>>","<<<",">>>"]); a=g(); n=r.choice([0,1,2,3,a.w-1,a.w//2,a.w,a.w+3,33,64]); b=leaf(r,[],True) if r.random()<.2 else E(f"{n}",32,True,leaf_ev(n,32,True)) if r.random()<.5 else E(f"7'd{n&127}",7,False,leaf_ev(n&127,7,False))
        def ev(W_,s_,a=a,b=b,op=op):
            x=a.ev(W_,s_); n=b.self()
            if op in("<<","<<<"): return (x<<n if n<4096 else 0)&M(W_)
            if op==">>" or not s_: return x>>n if n<4096 else 0
            return (S(x,W_)>>min(n,4096))&M(W_)
        return E(f"({a.t} {op} {b.t})",a.w,a.s,ev)
    if k<13:
        op=r.choice("~-~-+"); a=g(); return E(f"({op}{a.t})",a.w,a.s,lambda W_,s_,a=a,op=op:({"~":lambda x:~x,"-":lambda x:-x,"+":lambda x:x}[op](a.ev(W_,s_)))&M(W_))
    if k<15:
        c,a,b=test(r,d-1,names),g(),g(); return E(f"({c.t} ? {a.t} : {b.t})",max(a.w,b.w),a.s and b.s,lambda W_,s_:(a if c.self() else b).ev(W_,s_))
    if k==15:
        l=[g() for _ in range(r.choice([1,2,2,3]))]; 
        if any(re.fullmatch(r"\(?[-+~]?\(?\d+.*",x.t) and "'" not in x.t for x in l) or any(re.search(r"(?<!['\w])\d+(?![\w'])",x.t) for x in l): l=[leaf(r,[n for n in names]) if 0 else E("5'h15",5,False,leaf_ev(21,5,False))]
        l=[E("5'h15",5,False,leaf_ev(21,5,False)) if re.search(r"'[01](?![\w'])",x.t) or "G" in x.t or "PT" in x.t else x for x in l]
        l=[x if "$" not in x.t.replace("$signed","").replace("$unsigned","") else E("5'h15",5,False,leaf_ev(21,5,False)) for x in l]
        w=sum(x.w for x in l); v=0
        def ev(W_,s_,l=l):
            v=0
            for x in l: v=v<<x.w|x.self()
            return v&M(W_)
        n=r.choice([1,1,2,3])
        def ev2(W_,s_): v=0; u=ev(9999,0); [v:=v<<w|u for _ in range(n)]; return v&M(W_)
        t="{"+", ".join(x.t for x in l)+"}"; return E(t if n==1 else "{%d%s}"%(n,t),w*n,False,ev2)
    if k==16: a=g(); s=r.random()<.6; f=r.choice([("$signed","$unsigned"),("signed'","unsigned'")])[not s]; return E(f"{f}({a.t})",a.w,s,lambda W_,s_,a=a:leaf_ev(a.self(),a.w,s)(W_,s_))
    if k<19:
        a=g(); w=r.choice(W); w=8 if a.w==1 and w==1 and "'" in a.t else w; return E(f"{w}'({a.t})",w,a.s,lambda W_,s_,a=a,w=w:leaf_ev(a.ev(max(w,a.w),a.s)&M(w),w,a.s)(W_,s_))
    if k==19: a=g(); f=r.choice(["$countones","$clog2"]); 
    if k==19:
        def ev(W_,s_,a=a,f=f):
            x=a.self(); 
            if f=="$countones": x=bin(x).count("1")
            else: x=0 if x==0 else (x-1).bit_length()
            return x&M(W_)
        return E(f"{f}({a.t})",32,True,ev)
    if k==20: c=test(r,d-1,names); return c
    n=[x for x in names if x[1]>1]
    if not n: return leaf(r,names)
    a,w,s,v=r.choice(n); lo=r.randrange(w); hi=r.randrange(lo,w); return E(f"{a}[{hi}:{lo}]",hi-lo+1,False,leaf_ev(v>>lo&M(hi-lo+1),hi-lo+1,False)) if r.random()<.6 else E(f"{a}[{lo} +: {hi-lo+1}]",hi-lo+1,False,leaf_ev(v>>lo&M(hi-lo+1),hi-lo+1,False))
EXTRA=False
def extra(r,d,names):
    g=lambda:gen(r,d-1,names); k=r.randrange(12)
    if k<3:
        b=r.randrange(2); return E(f"'{b}",1,False,lambda W_,s_:M(W_)*b)
    if k==3:
        a=g(); a=a if not a.s else leaf(r,names); n=r.choice([0,1,2,3,5]) if not a.s else 1; return E(f"({a.t} ** {n})",a.w,a.s,lambda W_,s_:pow(a.ev(W_,s_),n)&M(W_))
    if k==4: # packed array parameter PA [3:0][7:0] = 32'h8f017f33 ; ascending PB [0:3][3:0] = 16'h9a3c
        i=r.randrange(4); j=r.randrange(4); c=r.randrange(6)
        if c==0: return E(f"PA[{i}]",8,False,leaf_ev(0x8f017f33>>8*i&255,8,False))
        if c==1: return E(f"PB[{i}]",4,False,leaf_ev(0x9a3c>>4*(3-i)&15,4,False))
        if c==2: return E(f"PA[{i}][{j}]",1,False,leaf_ev(0x8f017f33>>8*i+j&1,1,False))
        if c==3: return E("PA[2:1]",16,False,leaf_ev(0x017f,16,False))
        if c==4: return E("PB[1:2]",8,False,leaf_ev(0xa3,8,False))
        return E(f"PB[{i}][{j}:0]",j+1,False,leaf_ev(0x9a3c>>4*(3-i)&M(j+1),j+1,False))
    if k==5: # struct parameter PS = {a:3'd5 , b: signed 6'h2b, c: 9'h1f0}
        return r.choice([E("PS.a",3,False,leaf_ev(5,3,False)),E("PS.b",6,True,leaf_ev(0x2b,6,True)),E("PS.c",9,False,leaf_ev(0x1f0,9,False)),E("PS",18,False,leaf_ev(5<<15|0x2b<<9|0x1f0,18,False)),E("PS.b[4:2]",3,False,leaf_ev(2,3,False))])
    if k==6: # array of parameters PT[4] int / PU[0:2] signed 8
        i=r.randrange(4); return E(f"PT[{i}]",32,True,leaf_ev([7,(-9)&M(32),65536,3][i],32,True)) if r.random()<.5 else E(f"PU[{i%3}]",8,True,leaf_ev([0x81,0x7f,3][i%3],8,True))
    if k==7: # enum names
        return r.choice([E("EA",4,False,leaf_ev(9,4,False)),E("EB",4,False,leaf_ev(10,4,False)),E("FA",5,True,leaf_ev(0x1d,5,True)),E("GA",32,True,leaf_ev(M(32)-1,32,True))])
    if k==8:
        a=g(); return E(f"fa({a.t})",12,True,lambda W_,s_:leaf_ev((a.ev(max(8,a.w),a.s)&255)*3+0x7f0&0xfff,12,True)(W_,s_))
    if k==9: # inside, unsigned only
        a=g()
        if a.s: return leaf(r,names)
        l=[value(r,a.w) for _ in range(2)]; lo,hi=sorted(l); return E(f"({a.t} inside {{{lit(r,a.w,False,l[1])}, [{lit(r,a.w,False,lo)}:{lit(r,a.w,False,hi)}]}})",1,False,lambda W_,s_:int(lo<=a.self()<=hi or a.self()==l[1]))
    if k==10:
        w=r.choice([8,16,24]); a=g(); a=E(f"{w}'({a.t})",w,a.s,lambda W_,s_,a=a:leaf_ev(a.ev(max(w,a.w),a.s)&M(w),w,a.s)(W_,s_)); n=r.choice([1,4,8])
        def ev(W_,s_):
            x=a.self(); v=0
            for i in range(0,w,n): v=v<<n|(x>>i&M(n))
            return v&M(W_)
        return E(f"{w}'({{<<{n if n>1 else ''}{{{a.t}}}}})",w,False,ev)
    a=g(); return E(f"({a.t} {'==' if r.random()<.5 else '!='} '1)",1,False,(lambda W_,s_:int(a.self()==M(a.w))) if 0 else None) if 0 else E("$bits(PS)",32,True,leaf_ev(18,32,True))
def test(r,d,names):
    k=r.randrange(9)
    if k<5:
        a,b=gen(r,d-1,names),gen(r,d-1,names); op=r.choice(["<",">","<=",">=","==","!="]); w=max(a.w,b.w); s=a.s and b.s
        def ev(W_,s_):
            x,y=a.ev(w,s),b.ev(w,s); x,y=(S(x,w),S(y,w)) if s else (x,y); return int({"<":x<y,">":x>y,"<=":x<=y,">=":x>=y,"==":x==y,"!=":x!=y}[op])
        return E(f"({a.t} {op} {b.t})",1,False,ev)
    if k==5: a,b=test(r,d-1,names),test(r,d-1,names); op=r.choice(["&&","||"]); return E(f"({a.t} {op} {b.t})",1,False,lambda W_,s_:int(bool(a.self()) and bool(b.self()) if op=="&&" else bool(a.self()) or bool(b.self())))
    if k==6: a=gen(r,d-1,names); return E(f"(!{a.t})",1,False,lambda W_,s_:int(a.self()==0))
    a=gen(r,d-1,names); op=r.choice(["&","|","^","~&","~|","~^"]); 
    def ev(W_,s_):
        x=a.self(); z={"&":x==M(a.w),"|":x!=0,"^":bin(x).count("1")&1}[op[-1]]; return int(bool(z)!=(op[0]=="~"))
    return E(f"({op}{a.t})",1,False,ev)
PRE=" localparam logic [3:0][7:0] PA = 32'h8f017f33; localparam logic [0:3][3:0] PB = 16'h9a3c; typedef struct packed {logic [2:0] a; logic signed [5:0] b; logic [8:0] c;} ps_t; localparam ps_t PS = '{a: 3'd5, b: 6'sh2b, c: 9'h1f0}; localparam int PT [4] = '{7, -9, 65536, 3}; localparam logic signed [7:0] PU [0:2] = '{8'sh81, 8'sh7f, 8'sd3}; typedef enum logic [3:0] {EA = 4'd9, EB} e1_t; typedef enum logic signed [4:0] {FA = -5'sd3, FB = 5'sd2} e2_t; typedef enum {GA = -2, GB = 4} e3_t; function automatic logic signed [11:0] fa(input logic [7:0] x); return x * 3 + 12'h7f0; endfunction "
def small(e):
    if len(e.t)>420: raise X
    return e
def module(r,n):
    while True:
        try: return make(r,n)
        except X: pass
def make(r,n):
    names=[]; decl=[]
    for i in range(r.randrange(1,4)):
        w=r.choice(W); s=r.random()<.5; v=value(r,w); names.append((f"A{i}",w,s,v))
    gv=os.environ.get('GV') and r.randrange(0,12); names=names[:2]+[('g0',32,True,gv)] if os.environ.get('GV') else names
    lp=(PRE if EXTRA else "")+" ".join(f"localparam logic {'signed ' * s}[{w-1}:0] {a} = {lit(r,w,s,v)};" for a,w,s,v in names if a!="g0")
    fp=", ".join(f"input logic {'signed ' * s}[{w-1}:0] {a}" for a,w,s,v in names); call=", ".join(lit(r,w,s,v) for a,w,s,v in names)
    how=r.choice([*range(13),14,15,16,17]) if not os.environ.get('GV') else 20; e=small(gen(r,3,names)); tw=r.choice(W); ts=r.random()<.5; T=f"logic {'signed ' * ts}[{tw-1}:0]"
    typed=e.ev(max(tw,e.w),e.s)&M(tw); un=e.self(); e2=E("",tw,ts,leaf_ev(typed,tw,ts))
    chk=lambda x,v,w: f"assign bad = {{{x}}} != {w}'h{v:x};"
    ext=lambda v,w,s:(S(v,w) if s else v)&M(200)
    head=f"module q{n}(output bad); "; tail=" endmodule"
    if how==20:
        c=small(test(r,2,names)); return head+lp+f" for (genvar g0 = {gv}; g0 < {gv+1}; g0++) begin : b localparam {T} K = {e.t}; wire x; if ({c.t}) assign x = 1; else assign x = 0; wire [199:0] y; localparam U = {e.t}; assign y = {e.t}; wire [{tw-1}:0] z; if (1) begin localparam logic [7:0] H = g0 * 3 + 1; assign bad = K != {tw}'{'s'*ts}h{typed:x} || x != {c.self()} || $bits(U) != {e.w} || y != 200'h{e.ev(200,e.s) if e.w<=200 else e.self()&M(200):x} || H != {(gv*3+1)&255}; end end"+tail
    if how==0: return head+lp+f" localparam {T} K = {e.t}; "+chk("K",typed,tw)+tail
    if how==1: return head+lp+f" localparam K = {e.t}; wire [199:0] o = K; assign bad = o != 200'h{ext(un,e.w,e.s):x} || $bits(K) != {e.w};"+tail
    if how==2: c=small(test(r,3,names)); v=c.self(); return head+lp+f" if ({c.t}) assign bad = {1-v}; else assign bad = {v};"+tail
    if how==3: return head+lp+f" c{n} #(.K({e.t})) c(bad); endmodule module c{n} #(parameter {T} K = {tw}'d{3&M(tw)})(output bad); "+chk("K",typed,tw)+tail
    if how==4: return head+lp+f" c{n} #(.K({e.t})) c(bad); endmodule module c{n} #(parameter K = 2)(output bad); wire [199:0] o = K; assign bad = o != 200'h{ext(un,e.w,e.s):x};"+tail
    if how in(5,6):
        rt=f"function automatic {T} f({fp}); "; e3=None
        rt=(PRE if EXTRA else "")+rt
        body=f"return {e.t};" if r.random()<.5 else f"{T} t; t = 0; if ({(c:=small(test(r,2,names))).t}) t = {e.t}; else t = {(e3:=small(gen(r,2,names))).t}; f = t;"
        v=typed if e3 is None or c.self() else e3.ev(max(tw,e3.w),e3.s)&M(tw)
        use=f"localparam {T} K = f({call}); "+chk("K",v,tw) if how==5 else f"if (f({call}) == {tw}'h{v:x}) assign bad = 0; else assign bad = 1;"
        return head+rt+body+" endfunction "+use+tail
    if how==7: # runtime copy
        ws=" ".join(f"wire {'signed ' * s}[{w-1}:0] {a} = {lit(r,w,s,v)};" for a,w,s,v in names); return head+ws+f" wire {T} K = {e.t}; "+chk("K",typed,tw)+tail
    if how==8:
        c=E(*(e.t,e.w,e.s,e.ev)); v=un; items=[]; w=e.w; other=small(gen(r,1,names)); W_=max(w,other.w); s_=e.s and other.s; hit=e.ev(W_,s_)==other.ev(W_,s_)
        return head+lp+f" case ({e.t}) {other.t}: assign bad = {int(not hit)}; default: assign bad = {int(hit)}; endcase"+tail
    if how==9: # element of an array parameter / struct
        return head+lp+f" typedef struct packed {{logic [2:0] a; {T} b;}} st; localparam st K = '{{a: 3'd5, b: {e.t}}}; localparam {T} Q [2] = '{{{e.t}, K.b}}; assign bad = K != {{3'd5, {tw}'h{typed:x}}} || Q[0] != Q[1] || Q[1] != {tw}'h{typed:x};"+tail
    if how==10: # loop in a function
        k=r.randrange(2,9); v=0; a=e.ev(max(tw,e.w),e.s)&M(tw)
        for i in range(k): v=((v*3)+(a>>(i%tw))+i)&M(tw)
        a_=f"function automatic logic [{tw-1}:0] f({fp}); logic [{tw-1}:0] t, a; t = 0; a = {e.t}; for (int i = 0; i < {k}; i++) begin t = t * 3 + (a >> (i % {tw})) + i; end return t; endfunction "
        return head+(PRE if EXTRA else "")+a_+f"localparam logic [{tw-1}:0] K = f({call}); "+chk("K",v,tw)+tail
    if how==12: return f"package p{n}; {lp} localparam {T} K = {e.t}; localparam U = {e.t}; endpackage "+head+f"wire [199:0] o = p{n}::U; assign bad = o != 200'h{ext(un,e.w,e.s):x} || p{n}::K != {tw}'{'s'*ts}h{typed:x};"+tail
    if how==13: return head+lp+f" typedef enum {T} {{Z{n} = {e.t}}} et; et x; assign x = Z{n}; "+chk("x",typed,tw)+tail
    if how==14:   # a chain of parameters, one made from the other
        return head+lp+f" c{n} #(.A({e.t})) c(bad); endmodule module c{n} #(parameter {T} A = {tw}'d{2&M(tw)}, parameter {T} B = A ^ {tw}'d1, localparam D = B)(output bad); wire [199:0] o = D; assign bad = o != 200'h{ext(typed^1,tw,ts):x};"+tail
    if how==15:   # interface
        return f"interface i{n} #(parameter {T} K = {tw}'d{3&M(tw)}); logic [199:0] o; assign o = K; endinterface "+head+lp+f" i{n} #(.K({e.t})) c(); assign bad = c.o != 200'h{ext(typed,tw,ts):x};"+tail
    if how==16:   # genvar loop: how many rounds
        c=small(test(r,2,names)); k=r.randrange(1,6); return head+lp+f" wire [9:0] o; assign o[0] = 0; for (genvar i = 0; i < {k} && {c.t}; i++) begin assign o[i+1] = 1; end wire [9:0] z = o; assign bad = $bits(z) != 10 || z[{k if c.self() else 0}] != {int(bool(c.self()))} ;"+tail
    if how==17:   # nested functions with an output
        return head+(PRE if EXTRA else "")+f"function automatic void g({fp}, output {T} t); t = {e.t}; endfunction function automatic {T} f({fp}); {T} u; g({', '.join(a for a,*_ in names)}, u); return u; endfunction localparam {T} K = f({call}); "+chk("K",typed,tw)+tail
    un2=un%23+1
    return head+lp+f" wire [({un2}) + (({e.t}) != {e.w}'{'s'*e.s}h{un:x} ? 5 : 0) - 1:0] o; assign bad = $bits(o) != {un2};"+tail
def one(seed):
    r=random.Random(f"gconst{seed}"); N=60; mods=[module(r,n) for n in range(N)]; folder=tempfile.mkdtemp(prefix="gc_"); signal.signal(signal.SIGALRM,o.late); signal.alarm(95); refused=0; res=[]
    try:
        f=folder+"/t.sv"
        def run(text,top):
            open(f,"w").write(text); tree.verilator([f],top,folder,()); t=tree.load(folder,([f],top,())); return netlist.translate(t,{},lambda:tree.divisions([f],top,()))[::-1]
        def out(net,fnx):
            t=o.ours(net,fnx,{},(),1) if 0 else None
            import bench; side=bench.Side(o.Clocks({}),net,fnx,False); return side.step({n:0 for _,n,w in fnx.ingressi})
        while True:
            try:
                net,fnx=run("\n".join(mods)+f"\nmodule top(input i, output [{N-1}:0] bad); "+" ".join(f"q{n} u{n}(bad[{n}]);" for n in range(N))+" endmodule\n","top"); break
            except (tree.Stop,tree.NoReference) as x:
                m=re.search(r"t\.sv:(\d+):|^line (\d+)",str(x)); k=int(m[1] or m[2])-1 if m else -1
                if k<0 or k>=N or "assign bad = 0; endmodule //" in mods[k]: return seed,refused,[("STOP",str(x)[:300],"")]
                refused+=1; res.append(("refused",str(x)[:160],mods[k])); mods[k]=f"module q{k}(output bad); assign bad = 0; endmodule // "
        v=out(net,fnx)["bad"]
        for n in range(N):
            if v>>n&1:
                a,b=run(mods[n]+"\n",f"q{n}"); notes=[x[:150] for x in a.notes()]; res.append(("noted" if notes else "BAD",mods[n],notes))
        return seed,refused,res
    except Exception as x: return seed,refused,res+[("BROKEN",repr(x)[:300],"")]
    finally: signal.alarm(0); shutil.rmtree(folder,ignore_errors=True)
if "EXTRA" in os.environ: EXTRA=True
if __name__=="__main__":
    c={}
    with ProcessPoolExecutor(int(os.environ.get("J","1"))) as p:
        for s,ref,res in p.map(one,range(int(sys.argv[1]),int(sys.argv[2]))):
            c["refused"]=c.get("refused",0)+ref; c["seeds"]=c.get("seeds",0)+1
            for a,b,x in res:
                c[a]=c.get(a,0)+1
                if a!="noted" or "-v" in sys.argv: print(a,s,b,x,flush=True)
    print("COUNT by value constants |",c); sys.exit(bool(c.keys()&{"BAD","BROKEN"}))
