"""Functions at random with loops, `break`, `return`, arrays and structs, worked out before the circuit and while it runs, with the right value worked out here.    functions.py FIRST LAST [-v]"""
import os,sys,re,random,tempfile,shutil,signal
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); import constants as G, running as R
from constants import *
import bench
ENV=R.ENV
WS=[1,3,4,7,8,8,12,16,16,24,32,33,40,64]
class Ret(Exception): pass
class Brk(Exception): pass
class Cnt(Exception): pass
def ex(r,d,names):
    for _ in range(40):
        e=R.g0(r,d,names)
        if len(e.t)<140 and not re.search(r"\b[pvi]\d+\[",e.t): return e
    return R.leaf(r,names)
def te(r,names):
    for _ in range(40):
        e=R.t0(r,2,names)
        if len(e.t)<110 and not re.search(r"\b[pvi]\d+\[",e.t): return e
    return E("1'b1",1,False,lambda a,b:1)
def asg(e,w): return lambda:e.ev(max(w,e.w),e.s)&M(w)
steps=[0]
def make(r,n):
    args=[(f"p{i}",r.choice(WS),r.random()<.4,0) for i in range(r.randrange(1,4))]; loc=[(f"v{i}",r.choice(WS),r.random()<.4,0) for i in range(3)]
    aw=r.choice([4,8,16]); pw=r.choice([4,8]); sw=r.choice([5,8]); names=args+loc; tw=r.choice(WS); 
    idx=lambda:r.choice(args+loc)
    def sub(name,w,k):   # reading an element with a masked index
        a=idx(); 
        return E(f"{name}[2'({a[0]})]",w,False,lambda W_,s_:(ENV[name][ENV[a[0]]&3]&M(w))&M(W_)) if a[1]>=2 else E(f"{name}[{k}]",w,False,lambda W_,s_:(ENV[name][k])&M(W_))
    def e_(d=2):
        k=r.randrange(10)
        if k<2: x=sub("m",aw,r.randrange(4)); y=ex(r,1,names); w=max(x.w,y.w); return E(f"({x.t} + {y.t})",w,False,lambda W_,s_:(x.ev(W_,s_ and False)+y.ev(W_,False))&M(W_))
        if k==2: return sub("q",pw,r.randrange(4))
        if k==3: return E("s.b",sw,True,lambda W_,s_:(S(ENV["s"][1],sw) if s_ else ENV["s"][1])&M(W_))
        if k==4: return E("{s}",sw+3,False,lambda W_,s_:(ENV["s"][0]<<sw|ENV["s"][1])&M(W_))
        if k==5: return E("{q}",4*pw,False,lambda W_,s_:sum(ENV["q"][i]<<i*pw for i in range(4))&M(W_))
        return ex(r,d,names)
    def block(d,loop,k):
        l=[st(d,loop) for _ in range(k)]
        def go():
            for _,g in l: g()
        return " ".join(t for t,_ in l),go
    cnt=[0]
    def st(d,loop):
        k=r.randrange(22) if d>0 else r.randrange(12)
        if k<4:
            v=r.choice(loc); e=e_(); a=asg(e,v[1])
            def go(): ENV[v[0]]=a()
            return f"{v[0]} = {e.t};",go
        if k==4:
            v=r.choice(loc); e=e_(1); op=r.choice("+-*&|^"); w=max(v[1],e.w); s=v[2] and e.s
            def go():
                a=(S(ENV[v[0]],v[1]) if s else ENV[v[0]])&M(w); x=e.ev(w,s); ENV[v[0]]={"+":a+x,"-":a-x,"*":a*x,"&":a&x,"|":a|x,"^":a^x}[op]&M(v[1])
            return f"{v[0]} {op}= {e.t};",go
        if k==5:
            v=r.choice(loc); up=r.random()<.5
            def go(): ENV[v[0]]=(ENV[v[0]]+(1 if up else -1))&M(v[1])
            return f"{v[0]}{'++' if up else '--'};",go
        if k in(6,7):
            nm,w=r.choice([("m",aw),("q",pw)]); e=e_(1); a=asg(e,w); i=idx(); j=r.randrange(4); c=i[1]>=2 and r.random()<.6
            def go(): x=a(); ENV[nm][ENV[i[0]]&3 if c else j]=x
            return (f"{nm}[2'({i[0]})]" if c else f"{nm}[{j}]")+f" = {e.t};",go
        if k==8:
            e=e_(1); 
            if r.random()<.5:
                a=asg(e,sw)
                def go(): ENV["s"][1]=a()
                return f"s.b = {e.t};",go
            a=asg(e,3)
            def go(): ENV["s"][0]=a()
            return f"s.a = {e.t};",go
        if k==9:
            v=r.choice(loc); lo=r.randrange(v[1]); z=r.randrange(1,v[1]-lo+1); e=e_(1); a=asg(e,z)
            def go(): x=a(); ENV[v[0]]=ENV[v[0]]&~(M(z)<<lo)|x<<lo
            return r.choice([f"{v[0]}[{lo+z-1}:{lo}]",f"{v[0]}[{lo} +: {z}]",f"{v[0]}[{lo+z-1} -: {z}]"])+f" = {e.t};",go
        if k==10:
            e=e_(1); f=e_(1); v,u=r.sample(loc,2); t=v[1]+u[1]; a=E(f"{{{e.t}}}",e.w,False,lambda W_,s_:e.self()&M(W_))
            def go(): x=a.ev(max(t,a.w),False)&M(t); ENV[v[0]]=x>>u[1]; ENV[u[0]]=x&M(u[1])
            return f"{{{v[0]}, {u[0]}}} = {a.t};",go
        if k==11:
            e=[e_(1) for _ in range(4)]; a=[asg(x,pw) for x in e]
            def go(): ENV["q"]=[f() for f in a][::-1]
            return "q = '{"+", ".join(x.t for x in e)+"};",go
        if k<15:
            c=te(r,names); a,b=block(d-1,loop,r.randrange(1,3)),block(d-1,loop,1)
            def go():
                (a if c.self() else b)[1]()
            return f"if ({c.t}) begin {a[0]} end else begin {b[0]} end",go
        if k<18:
            cnt[0]+=1; i=f"i{cnt[0]}"; hi=r.randrange(1,5); down=r.random()<.3; names.append((i,32,True,0)); b=block(d-1,True,r.randrange(1,4)); names.pop()
            def go():
                for x in (range(hi-1,-1,-1) if down else range(hi)):
                    ENV[i]=x
                    try: b[1]()
                    except Cnt: pass
                    except Brk: break
            return (f"for (int {i} = {hi-1}; {i} >= 0; {i}--)" if down else f"for (int {i} = 0; {i} < {hi}; {i}++)")+f" begin {b[0]} end",go
        if k==18:
            v=r.choice(names); its=[]; e=e_(1); 
            for _ in range(r.randrange(1,4)): x=ex(r,0,names) if r.random()<.3 else R._leaf(r,[],True); its.append((x,block(d-1,loop,1)))
            z=block(d-1,loop,1); w=max([e.w]+[x.w for x,_ in its]); s=e.s and all(x.s for x,_ in its)
            def go():
                for x,b in its:
                    if e.ev(w,s)==x.ev(w,s): return b[1]()
                z[1]()
            return f"case ({e.t}) "+" ".join(f"{x.t}: begin {b[0]} end" for x,b in its)+f" default: begin {z[0]} end endcase",go
        if k==19 and loop:
            c=te(r,names); j=r.choice([("break",Brk),("continue",Cnt)])
            def go():
                if c.self(): raise j[1]
            return f"if ({c.t}) {j[0]};",go
        if k==20:
            c=te(r,names); e=e_(1); a=asg(e,tw)
            def go():
                if c.self(): raise Ret(a())
            return f"if ({c.t}) return {e.t};",go
        a=r.choice(args+loc); v=r.choice(loc); f=R.t0(r,1,[]) ; w=v[1]
        def go():   # helper with an output
            x=ENV[a[0]]; x=(S(x,a[1]) if a[2] else x)&M(16); ENV[v[0]]=((x*3+1)&M(16))&M(w)
        return f"h({a[0]}, {v[0]});" if w<=16 else f"{v[0]} = g({a[0]});",go
    b=block(3,False,r.randrange(3,7)); e=e_(2); fin=asg(e,tw)
    T=lambda w,s:f"logic {'signed ' * s}[{w-1}:0]"
    text=f"typedef struct packed {{logic [2:0] a; logic signed [{sw-1}:0] b;}} st_t; function automatic logic [15:0] g(input logic [15:0] x); return x * 3 + 1; endfunction function automatic {T(tw,0)} f("+", ".join(f"input {T(w,s)} {a}" for a,w,s,_ in args)+"); "+" ".join(f"{T(w,s)} {a};" for a,w,s,_ in loc)+f" logic [{aw-1}:0] m [4]; logic [3:0][{pw-1}:0] q; st_t s; "+" ".join(f"{a} = {i+1};" for i,(a,*_) in enumerate(loc))+f" m = '{{1, 2, 3, 4}}; q = '0; s = '0; {b[0]} return {e.t}; endfunction"
    text=re.sub(r"\bh\((\w+), (\w+)\);",r"\2 = g(\1);",text)
    def run(vals):
        ENV.clear(); ENV.update(dict(zip([a[0] for a in args],vals))); ENV.update({a:(i+1)&M(w) for i,(a,w,*_) in enumerate(loc)}); ENV.update(m=[x&M(aw) for x in(1,2,3,4)],q=[0]*4,s=[0,0])
        try: b[1](); return fin()
        except Ret as x: return x.args[0]
    return args,tw,text,run
def module(r,n):
    while True:
        args,tw,text,run=make(r,n)
        if len(text)>2500: continue
        vals=[value(r,a[1]) for a in args]
        try: v=run(vals)
        except X: continue
        break
    L=", ".join(f"{w}'{'s'*s}h{x:x}" for (a,w,s,_),x in zip(args,vals)); p=", ".join(f"input {'signed ' * s}[{w-1}:0] {a}" for a,w,s,_ in args); A=", ".join(a for a,*_ in args)
    how=r.randrange(3); early=[f"localparam logic [{tw-1}:0] K = f({L}); assign bad = K != {tw}'h{v:x};",f"if (f({L}) == {tw}'h{v:x}) assign bad = 0; else assign bad = 1;",f"localparam K = f({L}); localparam logic [{tw}:0] K2 [2] = '{{K, {{1'b1, f({L})}}}}; assign bad = K2[0] != {tw}'h{v:x} || K2[1] != {{1'b1, {tw}'h{v:x}}};"][how]
    return f"module q{n}({p}, output [{tw-1}:0] y, output bad); {text} assign y = f({A}); {early} endmodule",args,tw,run,vals
def one(seed):
    r=random.Random(f"gfun{seed}"); N=12; mods=[module(r,n) for n in range(N)]; texts=[m[0] for m in mods]; folder=tempfile.mkdtemp(prefix="gf_"); signal.signal(signal.SIGALRM,o.late); signal.alarm(150); refused=0; res=[]
    try:
        f=folder+"/t.sv"
        def run(text,top):
            open(f,"w").write(text); tree.verilator([f],top,folder,()); t=tree.load(folder,([f],top,())); return netlist.translate(t,{},lambda:tree.divisions([f],top,()))[::-1]
        while True:
            try:
                net,fnx=run("\n".join(texts)+"\nmodule top("+", ".join([f"input [{w-1}:0] v{n}_{a}" for n in range(N) for a,w,s,_ in mods[n][1]]+[f"output [{mods[n][2]-1}:0] y{n}" for n in range(N)]+[f"output [{N-1}:0] bad"])+"); "+" ".join(f"q{n} u{n}({', '.join(f'v{n}_{a}' for a,*_ in mods[n][1])}, y{n}, bad[{n}]);" for n in range(N))+" endmodule\n","top"); break
            except (tree.Stop,tree.NoReference) as x:
                m=re.search(r"t\.sv:(\d+):|^line (\d+)",str(x)); k=int(m[1] or m[2])-1 if m else -1
                if k<0 or k>=N or "//no" in texts[k]: return seed,refused,[("STOP",str(x)[:300],"")]
                refused+=1; res.append(("refused",str(x)[:200].replace("\n"," "),"")); texts[k]=texts[k].split("); typedef")[0]+"); assign y = 0; assign bad = 0; endmodule //no"
        side=bench.Side(o.Clocks({}),net,fnx,False); bad={}
        for tick in range(20):
            now={f"v{n}_{a}":value(r,w) for n in range(N) for a,w,*_ in mods[n][1]}; seen=side.step(now)
            for n in range(N):
                if "//no" in texts[n]: continue
                if seen["bad"]>>n&1: bad.setdefault(n,("EARLY",))
                try: x=mods[n][3]([now[f"v{n}_{a}"] for a,*_ in mods[n][1]])
                except X: continue
                if seen[f"y{n}"]!=x: bad.setdefault(n,("LATE",now,f"right {x:x} ours {seen[f'y{n}']:x}"))
        for n,b in bad.items():
            a,_=run(texts[n]+"\n",f"q{n}"); notes=[x[:100] for x in a.notes()]; res.append(("noted" if notes else "BAD",f"{texts[n]} {b[0]} {b[2:]} {[(k,hex(v)) for k,v in b[1].items() if k.startswith(f'v{n}_')] if len(b)>1 else ''}",notes))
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
    print("COUNT by value functions |",c); sys.exit(bool(c.keys()&{"BAD","BROKEN"}))
