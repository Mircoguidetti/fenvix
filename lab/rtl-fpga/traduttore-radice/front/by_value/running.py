"""The same expressions as constants.py while the circuit runs, in 24 places.    running.py FIRST LAST [-v]"""
import os,sys,re,random,tempfile,shutil,signal
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import constants as G
from constants import *
import bench
ENV={}
_leaf=G.leaf
def leaf(r,names,small=False):
    if names and r.random()<.75:
        n,w,s,_=r.choice(names); return E(n,w,s,lambda W_,s_,n=n,w=w:(S(ENV[n],w) if s_ else ENV[n])&M(W_))
    return _leaf(r,[],small)
G.leaf=leaf
_gen=G.gen
def gen(r,d,names):
    e=_gen(r,d,names); return e
def sel(r,d,names):   # replaces the constant selections of gconst by ones on ENV
    n=[x for x in names if x[1]>1]
    if not n: return leaf(r,names)
    a,w,s,_=r.choice(n); lo=r.randrange(w); hi=r.randrange(lo,w); k=hi-lo+1
    return E(f"{a}[{hi}:{lo}]",k,False,lambda W_,s_:(ENV[a]>>lo&M(k))&M(W_))
def g0(r,d,names):
    for _ in range(50):
        e=G.gen(r,d,names)
        if re.search(r"A\d\[\d+( \+)?:",e.t.replace(" +","")): continue
        if len(e.t)<350: return e
    return leaf(r,names)
def t0(r,d,names):
    for _ in range(50):
        e=G.test(r,d,names)
        if re.search(r"A\d\[",e.t): continue
        if len(e.t)<250: return e
    return E("1'b1",1,False,lambda a,b:1)
def module(r,n):
    names=[]
    for i in range(r.randrange(2,4)): names.append((f"A{i}",r.choice(W),r.random()<.5,0))
    tot=sum(x[1] for x in names); p=", ".join(f"input {'signed ' * s}[{w-1}:0] {a}" for a,w,s,v in names)
    e=g0(r,3,names); f=g0(r,2,names); c=t0(r,2,names); tw=r.choice(W); ts=r.random()<.5; T=f"logic {'signed ' * ts}[{tw-1}:0]"; asg=lambda e:lambda:e.ev(max(tw,e.w),e.s)&M(tw)
    how=r.randrange(24); ext=lambda v,w,s:(S(v,w) if s else v)&M(200); wide=lambda x,s,*others:x.ev(max(200,x.w,*(z.w for z in others)),s)&M(200); o="y"; b=""; val=None; more=""; pre=""
    args=", ".join(a for a,*_ in names); fp=", ".join(f"input logic {'signed ' * s}[{w-1}:0] {a}" for a,w,s,v in names)
    out=lambda x:ext(x,tw,ts)
    if how==0: b=f"{T} k; assign k = {e.t}; assign y = k;"; val=lambda:out(asg(e)())
    elif how==1: b=f"assign y = {e.t};"; val=lambda:wide(e,e.s)
    elif how==2: b=f"always_comb if ({c.t}) y = {e.t}; else y = {f.t};"; val=lambda:wide(x:=e if c.self() else f,x.s)
    elif how==3: b=f"always_comb case ({e.t}) {f.t}: y = 1; {c.t}: y = 2; default: y = 3; endcase"; w=max(e.w,f.w,c.w); s=e.s and f.s and c.s; val=lambda:1 if e.ev(w,s)==f.ev(w,s) else 2 if e.ev(w,s)==c.ev(w,s) else 3
    elif how==4: b=f"function automatic {T} g({fp}); if ({c.t}) return {e.t}; return {f.t}; endfunction assign y = g({args});"; val=lambda:out(asg(e if c.self() else f)())
    elif how==5: b=f"k{n} u({e.t}, y);"; more=f" module k{n}(input {T} a, output [199:0] y); assign y = a; endmodule"; val=lambda:out(asg(e)())
    elif how==6: b=f"logic [7:0] m; assign m = {T.replace('logic ','').replace(' ','') and '8'}'({e.t}); assign y = m;"; val=lambda:e.ev(max(8,e.w),e.s)&255
    elif how==7:
        op=r.choice("+-*&|^"); 
        def val():
            w=max(tw,e.w); s=ts and e.s; a=asg(f)(); a=(S(a,tw) if s else a)&M(w); x=e.ev(w,s); return out({"+":a+x,"-":a-x,"*":a*x,"&":a&x,"|":a|x,"^":a^x}[op]&M(tw))
        b=f"{T} k; always_comb begin k = {f.t}; k {op}= {e.t}; end assign y = k;"
    elif how==8: b=f"logic [2:0][{tw-1}:0] v; always_comb begin v = '0; v[{'1'}] = {e.t}; end assign y = v;"; val=lambda:(asg(e)()<<tw)&M(3*tw)&M(200)
    elif how==9: b=f"logic [199:0] v; always_comb begin v = '1; v[7 +: {min(tw,190)}] = {e.t}; end assign y = v;"; z=min(tw,190); val=lambda:M(200)&~(M(z)<<7)|(e.ev(max(z,e.w),e.s)&M(z))<<7
    elif how==10: b=f"struct packed {{logic a; {T} b; logic c;}} s; assign s = '{{a: 1'b1, b: {e.t}, c: {c.t}}}; assign y = {{s}};"; val=lambda:(1<<tw+1|asg(e)()<<1|c.self())&M(200)
    elif how==11: b=f"task automatic q({fp}, output {T} o, output logic o2); o = {e.t}; o2 = {c.t}; endtask {T} k; logic k2; always_comb q({args}, k, k2); assign y = {{k, k2}};"; val=lambda:(asg(e)()<<1|c.self())&M(200)
    elif how==12: b=f"always_comb begin y = 0; for (int i = 0; i < 4; i++) begin if ({c.t}) continue; y = (y << 3) + ({e.t}); end end"; val=lambda:0 if c.self() else __import__('functools').reduce(lambda a,_:((a<<3)+wide(e,False))&M(200),range(4),0)
    elif how==13: b=f"{T} m [2]; assign m = '{{{e.t}, {f.t}}}; assign y = m[{c.t}];"; val=lambda:out(asg(f if c.self() else e)())
    elif how==14 and e.w<200: b=f"assign y = ({e.t}) >>> ({c.t});"; val=lambda:(S(e.ev(200,e.s),200)>>c.self())&M(200) if e.s else e.ev(200,e.s)>>c.self()
    elif how==15: b=f"let lt(a, b) = a ? b : {f.t}; assign y = lt(({c.t}), ({e.t}));"; s=e.s and f.s; val=lambda:wide(e if c.self() else f,s,e,f)
    elif how==16: b=f"wire [{e.w-1}:0] z; assign z = {{{e.t}}}; assign y = z;"; val=lambda:e.self()
    elif how==17: b=f"assign y[199:1] = '0; assign y[0] = {c.t};"; val=lambda:c.self()
    elif how==18: b=f"{T} k; always_comb begin k = 0; unique case (1'b1) ({c.t}): k = {e.t}; default: k = {f.t}; endcase end assign y = k;"; val=lambda:out(asg(e if c.self() else f)())
    elif how==19: b=f"typedef logic {'signed ' * ts}[{tw-1}:0] ty; assign y = ty'({e.t});"; val=lambda:out(asg(e)())
    elif how==20: b=f"i{n} u(); assign u.a = {e.t}; assign y = u.b;"; pre=f"interface i{n}; {T} a; {T} b; assign b = a; endinterface "; val=lambda:out(asg(e)())
    elif how==21: b=f"wire {'signed ' * ts}[{tw-1}:0] z [3]; for (genvar i = 0; i < 3; i++) begin : g if (i == 1) assign z[i] = {e.t}; else assign z[i] = {f.t}; end assign y = {c.t} ? z[1] : z[2];"; val=lambda:out(asg(e if c.self() else f)())
    elif how==22: b=f"always_comb begin y = 0; while (y < 3 && ({c.t})) y = y + 1; y = y | (({e.t}) != 0) << 4; end"; val=lambda:(3 if c.self() else 0)|(e.ev(max(e.w,32),e.s)!=0)<<4; b=b.replace("while (y < 3 && ","for (int i = 0; i < 3; i++) if (")
    else: b=f"logic [1:0] z; assign z = {{({e.t}) == ({f.t}), ({e.t}) <= ({f.t})}}; assign y = z;"; w=max(e.w,f.w); s=e.s and f.s; val=lambda:(e.ev(w,s)==f.ev(w,s))<<1|((S(e.ev(w,s),w)<=S(f.ev(w,s),w)) if s else e.ev(w,s)<=f.ev(w,s))
    return f"{pre}module q{n}({p}, output logic [199:0] y); {G.PRE if G.EXTRA else ""} {b} endmodule{more}",names,val,how
def one(seed):
    r=random.Random(f"grun{seed}"); N=20; mods=[module(r,n) for n in range(N)]; texts=[m[0] for m in mods]; folder=tempfile.mkdtemp(prefix="gr_"); signal.signal(signal.SIGALRM,o.late); signal.alarm(120); refused=0; res=[]
    try:
        f=folder+"/t.sv"
        def run(text,top):
            open(f,"w").write(text); tree.verilator([f],top,folder,()); t=tree.load(folder,([f],top,())); return netlist.translate(t,{},lambda:tree.divisions([f],top,()))[::-1]
        while True:
            try:
                net,fnx=run("\n".join(texts)+"\nmodule top("+", ".join([f"input [{w-1}:0] v{n}_{a}" for n in range(N) for a,w,s,_ in mods[n][1]]+[f"output [199:0] y{n}" for n in range(N)])+"); "+" ".join(f"q{n} u{n}({', '.join(f'v{n}_{a}' for a,*_ in mods[n][1])}, y{n});" for n in range(N))+" endmodule\n","top"); break
            except (tree.Stop,tree.NoReference) as x:
                m=re.search(r"t\.sv:(\d+):|^line (\d+)",str(x)); k=int(m[1] or m[2])-1 if m else -1
                if k<0 or k>=N or "//no" in texts[k]: return seed,refused,[("STOP",str(x)[:300],"")]
                refused+=1; res.append(("refused",str(x)[:200],texts[k])); texts[k]=texts[k][texts[k].index("module q"):].split(");")[0]+"); assign y = 0; endmodule //no"
        side=bench.Side(o.Clocks({}),net,fnx,False); bad={}
        for tick in range(25):
            now={f"v{n}_{a}":value(r,w) for n in range(N) for a,w,*_ in mods[n][1]}; seen=side.step(now)
            for n in range(N):
                if "//no" in texts[n]: continue
                ENV.clear(); ENV.update({a:now[f"v{n}_{a}"] for a,*_ in mods[n][1]})
                try: x=mods[n][2]()&M(200)
                except X: continue
                if seen[f"y{n}"]!=x: bad.setdefault(n,(dict(ENV),f"right {x:x} ours {seen[f'y{n}']:x}"))
        for n,b in bad.items():
            a,_=run(texts[n]+"\n",f"q{n}"); notes=[x[:120] for x in a.notes()]; res.append(("noted" if notes else "BAD",f"how {mods[n][3]} {texts[n]} {({k:hex(v) for k,v in b[0].items()})} {b[1]}",notes))
        return seed,refused,res
    except Exception as x: return seed,refused,res+[("BROKEN",repr(x)[:300],"")]
    finally: signal.alarm(0); shutil.rmtree(folder,ignore_errors=True)
if __name__=="__main__":
    c={}
    with ProcessPoolExecutor(int(os.environ.get("J","1"))) as p:
        for s,ref,res in p.map(one,range(int(sys.argv[1]),int(sys.argv[2]))):
            c["seeds"]=c.get("seeds",0)+1
            for a,b,x in res:
                c[a]=c.get(a,0)+1
                if a!="noted" or "-v" in sys.argv: print(a,s,b,x,flush=True)
    print("COUNT by value running |",c); sys.exit(bool(c.keys()&{"BAD","BROKEN"}))
