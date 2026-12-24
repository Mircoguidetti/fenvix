"""Own generator + own reference model written from IEEE 1800 (two values; everything that would give x is avoided)."""
import random
M=lambda w:(1<<w)-1
def sx(v,w): return v-(1<<w) if v>>(w-1)&1 else v
def ext(v,w,W,S):
    if W<=w: return v&M(W)
    return (sx(v,w)&M(W)) if S else v
class E:
    """text, w, s, ev(env,W,S): context determined evaluation"""
    def __init__(s,t,w,sg,ev): s.t,s.w,s.s,s.ev=t,w,sg,ev
    def self(s,env): return s.ev(env,s.w,s.s)
def leaf(t,w,s,get): return E(t,w,s,lambda env,W,S:ext(get(env),w,W,S))
class V:
    def __init__(s,name,w,sg,dims=(),kind="reg",fields=None): s.name,s.w,s.s,s.dims,s.kind,s.fields=name,w,sg,dims,kind,fields
class Brk(Exception): pass
class Cont(Exception): pass
class Ret(Exception): pass
class Gen:
    def __init__(g,r,opts=()):
        g.r=r; g.opts=opts; g.vars=[]; g.n=0; g.funcs=[]; g.depth=3; g.nest=0
    def nm(g,p="v"): g.n+=1; return f"{p}{g.n}"
    # ---- expressions
    def num(g,w=None):
        r=g.r; w=w or r.choice([1,2,3,4,5,8,8,16,31,32,33,64,70]); v=r.choice([0,1,M(w),1<<(w-1),r.getrandbits(w),r.getrandbits(w)])&M(w); s=r.random()<.35
        if r.random()<.25 and v<2**31: v=v&0xff; return E(str(v),32,True,lambda e,W,S:ext(v,32,W,S))
        return E(f"{w}'{'s' if s else ''}{'h%x'%v}",w,s,lambda e,W,S:ext(v,w,W,S))
    def rd(g,sc):
        """leaf read"""
        r=g.r; v=r.choice(sc)
        if v.dims:
            return g.elem(v,sc)
        k=r.random()
        if v.fields and r.random()<.5:
            f,lo,w,s=r.choice(v.fields); return leaf(f"{v.name}.{f}",w,s,lambda e:e[v.name]>>lo&M(w))
        if k<.6 or v.w==1: return leaf(v.name,v.w,v.s,lambda e:e[v.name])
        if k<.72:
            hi=r.randrange(v.w); lo=r.randrange(hi+1); w=hi-lo+1; return leaf(f"{v.name}[{hi}:{lo}]",w,False,lambda e:e[v.name]>>lo&M(w))
        w=r.choice([1,1,2,3,4,8]); w=min(w,v.w); i=g.idx(v.w-w+1,sc)
        if w==1 and r.random()<.7: return leaf(f"{v.name}[{i.t}]",1,False,lambda e:e[v.name]>>i.self(e)&1)
        return leaf(f"{v.name}[{i.t} +: {w}]",w,False,lambda e:e[v.name]>>i.self(e)&M(w))
    def idx(g,n,sc):
        """index expression surely in 0..n-1"""
        r=g.r
        if n==1: return g.k(0)
        if r.random()<.3 or g.nest>1: return g.k(r.randrange(n))
        cand=[v for v in sc if not v.dims and (1<<v.w)<=n and not v.s]
        if cand and r.random()<.6: v=r.choice(cand); return leaf(v.name,v.w,False,lambda e:e[v.name])
        g.nest+=1; a=g.ex(sc,1); g.nest-=1
        return E(f"({w}'(({{{a.t}}}) % {n+0}))" if False else f"(($unsigned({a.t})) % {n})",max(a.w,32),False,lambda e,W,S:(a.self(e)%n)&M(W))
    def near(g,n,sc):
        """an index of just enough bits for n places: it may be past the end when n is not a power of two"""
        g.nest+=1; x=g.ex(sc,1); g.nest-=1; w=max((n-1).bit_length(),1); return leaf(f"$unsigned({w}'({x.t}))",w,False,lambda e:x.ev(e,max(w,x.w),x.s)&M(w))
    def k(g,v): return E(str(v),32,True,lambda e,W,S:v&M(W))
    def elem(g,v,sc):
        ii=[g.idx(d,sc) for d in v.dims]
        def at(e):
            a=0
            for i,d in zip(ii,v.dims): a=a*d+i.self(e)
            return a
        t=v.name+"".join(f"[{i.t}]" for i in ii)
        if v.w>1 and g.r.random()<.25:
            hi=g.r.randrange(v.w); lo=g.r.randrange(hi+1); return leaf(f"{t}[{hi}:{lo}]",hi-lo+1,False,lambda e:e[v.name][at(e)]>>lo&M(hi-lo+1))
        return leaf(t,v.w,v.s,lambda e:e[v.name][at(e)])
    def ex(g,sc,d=None):
        r=g.r; d=g.depth if d is None else d
        if d<=0 or r.random()<.12: return g.rd(sc) if r.random()<.85 and sc else g.num()
        k=r.random(); a=lambda:g.ex(sc,d-1)
        if k<.30:
            x,y=a(),a(); o=r.choice("+ - * & | ^ ~^ + -".split()); w,s=max(x.w,y.w),x.s and y.s
            if o=="*" and w>64: o="+"
            f={"+":lambda p,q:p+q,"-":lambda p,q:p-q,"*":lambda p,q:p*q,"&":lambda p,q:p&q,"|":lambda p,q:p|q,"^":lambda p,q:p^q,"~^":lambda p,q:~(p^q)}[o]
            return E(f"({x.t} {o} {y.t})",w,s,lambda e,W,S:f(x.ev(e,W,S),y.ev(e,W,S))&M(W))
        if k<.35:
            x,y=a(),a(); w,s=max(x.w,y.w),x.s and y.s
            if w>64: return E(f"(~{x.t})",x.w,x.s,lambda e,W,S:~x.ev(e,W,S)&M(W))
            o=r.choice("/%"); 
            # divisor |1 keeps it from 0
            def f(e,W,S):
                p,q=x.ev(e,W,S),y.ev(e,W,S)|1
                if S:
                    P,Q=sx(p,W),sx(q,W); z=abs(P)//abs(Q); z=-z if (P<0)!=(Q<0) else z
                    return (z if o=="/" else P-z*Q)&M(W)
                return (p//q if o=="/" else p%q)&M(W)
            one="1'b1" if not y.s else "2'sb01"
            return E(f"({x.t} {o} ({y.t} | {one}))",w if w>1 or not y.s else 2 if y.s else w,s,f)
        if k<.43:
            x,y=a(),g.ex(sc,min(d-1,1)); o=r.choice(["<<",">>",">>>","<<<"])
            def f(e,W,S):
                p,n=x.ev(e,W,S),y.self(e)
                if o in("<<","<<<"): return (p<<n)&M(W) if n<W else 0
                if o==">>>" and S: return (sx(p,W)>>min(n,W))&M(W)
                return p>>n if n<W else 0
            return E(f"({x.t} {o} {y.t})",x.w,x.s,f)
        if k<.53:
            x,y=a(),a(); w,s=max(x.w,y.w),x.s and y.s; o=r.choice(["==","!=","<","<=",">",">=","===","!=="]); c={"==":lambda p,q:p==q,"===":lambda p,q:p==q,"!=":lambda p,q:p!=q,"!==":lambda p,q:p!=q,"<":lambda p,q:p<q,"<=":lambda p,q:p<=q,">":lambda p,q:p>q,">=":lambda p,q:p>=q}[o]
            def f(e):
                p,q=x.ev(e,w,s),y.ev(e,w,s)
                if s: p,q=sx(p,w),sx(q,w)
                return int(c(p,q))
            return leaf(f"({x.t} {o} {y.t})",1,False,f)
        if k<.58:
            x,y=a(),a(); o=r.choice(["&&","||"]); return leaf(f"({x.t} {o} {y.t})",1,False,(lambda e:int(x.self(e)!=0 and y.self(e)!=0)) if o=="&&" else lambda e:int(x.self(e)!=0 or y.self(e)!=0))
        if k<.68:
            c,x,y=g.ex(sc,min(1,d-1)),a(),a(); return E(f"({c.t} ? {x.t} : {y.t})",max(x.w,y.w),x.s and y.s,lambda e,W,S:x.ev(e,W,S) if c.self(e) else y.ev(e,W,S))
        if k<.76:
            xs=[a() for _ in range(r.choice([2,2,3]))]; w=sum(x.w for x in xs)
            if w>200: return xs[0]
            def f(e):
                v=0
                for x in xs: v=v<<x.w|x.self(e)
                return v
            return leaf("{"+", ".join(x.t if not x.t.isdigit() else f"32'd{x.t}" for x in xs)+"}",w,False,f)
        if k<.79:
            x=a(); n=r.randint(1,4)
            if x.w*n>200: return x
            if x.t.isdigit(): return x
            return leaf(f"{{{n}{{{x.t}}}}}",x.w*n,False,lambda e:sum(x.self(e)<<(j*x.w) for j in range(n)))
        if k<.86:
            x=a(); o=r.choice(["~","-","+","~","-"]); return E(f"({o}{x.t})",x.w,x.s,lambda e,W,S:{"~":~x.ev(e,W,S),"-":-x.ev(e,W,S),"+":x.ev(e,W,S)}[o]&M(W))
        if k<.91:
            x=a(); o=r.choice(["&","|","^","~&","~|","~^","!"])
            def f(e):
                v=x.self(e); z={"&":v==M(x.w),"|":v!=0,"^":bin(v).count("1")&1}[o[-1] if o!="!" else "|"]; return int(z)^(o[0] in "~!")
            return leaf(f"({o}{x.t})",1,False,f)
        if k<.96:
            x=a(); s=r.random()<.6; return leaf(f"{'$signed' if s else '$unsigned'}({x.t})",x.w,s,lambda e:x.self(e))
        if k<.98:
            x=a(); w=r.choice([1,3,8,17,40]); return leaf(f"{w}'({x.t})",w,x.s,lambda e:x.ev(e,max(w,x.w),x.s)&M(w))
        if g.funcs:
            f=r.choice(g.funcs); args=[a() for _ in f.params]
            return leaf(f"{f.name}({', '.join(x.t for x in args)})",f.w,f.s,lambda e:f.call([asg(x,p.w)(e) for x,p in zip(args,f.params)]))
        x=a(); ks=[r.getrandbits(3) for _ in range(3)]
        return leaf(f"({x.t} inside {{{', '.join(map(str,ks))}}})",1,False,lambda e:int(any(x.ev(e,max(x.w,32),x.s)==q for q in ks)))
def asg(x,w):
    """value of x assigned to w bits"""
    return lambda e:x.ev(e,max(w,x.w),x.s)&M(w)

class Func:
    def __init__(f,name,w,s,params,locs): f.name,f.w,f.s,f.params,f.locs=name,w,s,params,locs
    def call(f,vals):
        e={p.name:v for p,v in zip(f.params,vals)}; e[f.name]=0
        for v,x in f.locs: e[v.name]=x
        e["#nb"]=None
        try: f.body(e)
        except Ret: pass
        return e[f.name]
def ins(old,w,lo,n,v):
    """bits past the end are lost"""
    m=(M(n)<<lo)&M(w); return old&~m|(v<<lo)&m
class S(Gen):
    # ---- left sides: (text, width, store(env, value, nb))
    def lhs(g,vs,sc,nb,whole=False):
        r=g.r; v=r.choice(vs); own=getattr(v,"own",None)
        def put(e,fn):
            if nb: e["#nb"].append((v.name,fn))
            else: e[v.name]=fn(e[v.name])
        if v.dims:
            oor=r.random()<.15
            ii=[g.near(d,sc) if oor and v.kind=="mem" else g.idx(d,sc) for d in v.dims]; n=1
            for d in v.dims: n*=d
            t=v.name+"".join(f"[{i.t}]" for i in ii); part=v.w>1 and r.random()<.35
            if part: hi=r.randrange(v.w); lo=r.randrange(hi+1)
            else: hi,lo=v.w-1,0
            def st(e,x):
                a=0; ok=True
                for i,d in zip(ii,v.dims):
                    k=i.self(e); k=sx(k,i.w) if i.s else k; ok=ok and 0<=k<d; a=a*d+k
                if not ok: return
                def fn(old):
                    new=list(old); new[a]=ins(old[a],v.w,lo,hi-lo+1,x); return new
                put(e,fn)
            return t+(f"[{hi}:{lo}]" if part else ""),hi-lo+1,st
        lo0,w0=own or (0,v.w); k=r.random()
        if v.fields and not own and k<.4:
            f,lo,w,s=r.choice(v.fields); return f"{v.name}.{f}",w,lambda e,x:put(e,lambda old:ins(old,v.w,lo,w,x))
        if whole or k<.55 or w0==1:
            t=v.name if not own else f"{v.name}[{lo0+w0-1}:{lo0}]"
            return t,w0,lambda e,x:put(e,lambda old:ins(old,v.w,lo0,w0,x))
        if k<.75 or own:
            hi=r.randrange(w0); lo=r.randrange(hi+1); return f"{v.name}[{lo0+hi}:{lo0+lo}]",hi-lo+1,lambda e,x:put(e,lambda old:ins(old,v.w,lo0+lo,hi-lo+1,x))
        w=min(v.w,r.choice([1,1,2,4,5])); i=g.idx(v.w,sc) if r.random()<.6 else g.near(v.w,sc)   # may go past the end
        def st(e,x):
            k=i.self(e); k=sx(k,i.w) if i.s else k
            if k<0:
                if k+w<=0: return
                x>>=-k; n=w+k; k0=0
            else: n,k0=w,k
            if k0>=v.w: return
            put(e,lambda old:ins(old,v.w,k0,n,x))
        def stu(e,x):
            k=i.self(e)
            if k<v.w: put(e,lambda old:ins(old,v.w,k,w,x))
        if i.s: return f"{v.name}[$unsigned({i.t}) +: {w}]",w,stu
        return f"{v.name}[{i.t}{'' if w==1 else ' +: %d'%w}]",w,st
    # ---- statements: (lines, run(env))
    def assign(g,vs,sc,nb,whole=False):
        r=g.r
        if r.random()<.08 and len(vs)>1 and not whole:
            a,b=r.sample(vs,2); a,b=g.lhs([a],sc,nb),g.lhs([b],sc,nb); x=g.ex(sc); w=a[1]+b[1]; f=asg(x,w)
            def run(e): v=f(e); a[2](e,v>>b[1]); b[2](e,v&M(b[1]))
            return [f"{{{a[0]}, {b[0]}}} {'<=' if nb else '='} {x.t};"],run
        t,w,st=g.lhs(vs,sc,nb,whole); x=g.ex(sc); f=asg(x,w)
        return [f"{t} {'<=' if nb else '='} {x.t};"],lambda e:st(e,f(e))
    def block(g,n,mk):
        ps=[mk() for _ in range(n)]
        def run(e):
            for _,f in ps: f(e)
        return [l for p in ps for l in p[0]],run
    def stmt(g,sc,targets,d,loop=False,fn=False):
        """targets: [(vars, nb)]"""
        r=g.r; k=r.random(); sub=lambda:g.block(r.randint(1,3),lambda:g.stmt(sc,targets,d-1,loop,fn)); ind=lambda ls:["  "+l for l in ls]
        if fn and k>.95: 
            return ["return;"] if not isinstance(fn,Func) else [f"return {fn.name};"],g.raiser(Ret)
        if loop and k>.9: c=r.random()<.5; e0=g.ex(sc,1); return [f"if ({e0.t}) {'break' if c else 'continue'};"],g.iff(e0,Brk if c else Cont)
        if d<=0 or k<.45: vs,nb=r.choice(targets); return g.assign(vs,sc,nb)
        if k<.70:
            c=g.ex(sc,2); a=sub(); b=sub() if r.random()<.6 else None
            def run(e):
                if c.self(e): a[1](e)
                elif b: b[1](e)
            return [f"if ({c.t}) begin",*ind(a[0]),*(["end else begin",*ind(b[0])] if b else []),"end"],run
        if k<.85:
            kind=r.choice(["case","casez","case inside","case"]); c=g.rd(sc) if r.random()<.8 else g.ex(sc,1); w=min(c.w,6); items=[]
            for _ in range(r.randint(1,6)):
                m=M(w) if kind!="casez" else r.getrandbits(w)|r.getrandbits(w); v=r.getrandbits(w)&m; 
                vals=[(m,v)]+([(M(w),r.getrandbits(w))] if r.random()<.3 else []); items.append((vals,sub()))
            de=sub() if r.random()<.6 else None
            lit=lambda m,v:f"{w}'b"+"".join("?" if not m>>j&1 else str(v>>j&1) for j in range(w-1,-1,-1))
            sel=E(f"{c.t}",c.w,c.s,c.ev)
            def run(e):
                x=c.ev(e,max(c.w,w),False)   # items are unsigned, so all is unsigned
                for vals,b in items:
                    if any((x&m|0)==v and x>>w==0 if m==M(w) else (x&m)==v and x>>w==0 for m,v in vals): return b[1](e)
                if de: de[1](e)
            pre="unique " if False else ""
            head=f"{pre}{kind.split()[0]} ({c.t}){' inside' if 'inside' in kind else ''}"; ls=[head]
            for vals,b in items: ls+=["  "+", ".join(lit(m,v) for m,v in vals)+": begin",*ind(ind(b[0])),"  end"]
            if de: ls+=["  default: begin",*ind(ind(de[0])),"  end"]
            return ls+["endcase"],run
        i=V(g.nm("i"),32,True); n=r.randint(1,6) if 'loopy' not in g.opts or r.random()<.6 else r.choice([66,70]); vk=r.random()<(.35 if 'loopy' not in g.opts else .6); lim=g.rd([v for v in sc if not v.dims and not v.s and v.w<=3]) if vk and any(not v.dims and not v.s and v.w<=3 for v in sc) else g.k(n)
        ii=V(i.name,32,True); old=targets; 
        b=g.block(r.randint(1,2),lambda:g.stmt([*sc,ii],targets,d-1,True,fn))
        def run(e):
            e[i.name]=0
            while e[i.name]<lim.self(e):
                try: b[1](e)
                except Brk: break
                except Cont: pass
                e[i.name]+=1
            e.pop(i.name)
        return [f"for (int {i.name} = 0; {i.name} < {lim.t}; {i.name}++) begin",*ind(b[0]),"end"],run
    def raiser(g,x):
        def run(e): raise x
        return run
    def iff(g,c,x):
        def run(e):
            if c.self(e): raise x
        return run

class Module(S):
    def __init__(m,name,r,opts=()):
        super().__init__(r,opts); m.name=name; m.lines=[]; m.comb=[]; m.ff=[]; m.depth=r.choice([1,2,2,3]) if 'small' not in opts else 1; m.decl=[]
        two=r.random()<.3; m.clocks={"clk":(2,0)} if not two else r.choice([{"clk":(2,0),"clk2":(6,1)},{"clk":(2,0),"clk2":(4,0)},{"clk":(2,0),"clk2":(2,0)},{"clk":(4,0),"clk2":(6,1)}])
        m.inputs=[]; m.outputs=[]
        for _ in range(r.randint(2,5)): m.inputs.append(m.mkvar("in"))
        m.resets=[]
        if r.random()<.6: m.resets.append(("rst_n",0))
        if r.random()<.2: m.resets.append(("rst",1))
        for _ in range(r.randint(0,2)): m.func()
        regs=[]; m.sense={}   # name -> last
        ways=[("posedge","clk")]*4+[("negedge","clk")]
        if two: ways+=[("posedge","clk2")]*2
        glue=[]
        if r.random()<.25:   # divided clock
            m.decl.append("reg div;"); m.vars.append(V("div",1,False)); m.lines+=["always @(posedge clk) div <= ~div;"]
            m.ff.append(([("posedge","clk")],lambda e:e["#nb"].append(("div",lambda o:o^1)))); ways+=[("posedge","div")]*2+[("negedge","div")]
        gate=r.random()<.25
        if gate: ways+=[("posedge","gclk")]*2
        plan=[]
        for _ in range(r.randint(1,4) if 'small' not in opts else 1):
            own=[m.mkvar("reg",mem=r.random()<.35) for _ in range(r.randint(1,2))]; tmp=[m.mkvar("tmp")] if r.random()<.4 else []
            plan.append((r.choice(ways),own,tmp)); regs+=own; m.decl+=[m.dec(v) for v in own+tmp]
        if r.random()<.3 and len(plan)>1:   # one vector shared, each process its own bits
            v=V(m.nm("sh"),r.choice([8,16,40,70]),False); m.decl.append(m.dec(v)); at=0; n=len(plan); w=v.w//n; regs.append(v); m.vars.append(v)
            for k,(_,own,_) in enumerate(plan):
                u=V(v.name,v.w,False); u.own=(k*w,w); own.append(u)
        m.vars+=[v for v in m.inputs]+[v for v in regs if v.name[:2]!="sh"]+[v for _,_,t in plan for v in t]
        base=[*m.inputs,*regs]
        if gate:
            en=m.ex(regs,1); m.decl.append("reg gl; wire gclk;"); m.lines+=[f"always_latch if (!clk) gl = {en.t};","assign gclk = clk & gl;"]; f=asg(en,1)
            m.vars+=[V("gl",1,False),V("gclk",1,False)]
            def gl(e):
                if not e["clk"]: e["gl"]=f(e)
                e["gclk"]=e["clk"]&e["gl"]
            m.comb.append(gl)
        wires=[]
        for _ in range(r.randint(1,4) if 'small' not in opts else 1): wires+=m.mkcomb([*base,*wires])
        m.vars+=wires
        for (edge,ck),own,tmp in plan:
            derived=ck in("div","gclk"); sc=[*base,*tmp]+([] if derived else wires); tg=[(own,'messy' not in opts or r.random()<.85)]*3+([(tmp,False)] if tmp else [])
            
            if 'messy' in opts and r.random()<.3 and not derived:
                pa=[]
                for v in [v for v in [*m.inputs,*regs,*wires] if not v.dims and not v.fields][:12]:
                    if r.random()<.3: f=r.choice(["$past","$past","$sampled","$rose","$fell","$stable","$changed"]); pa.append(E(f"{f}({v.name}{', 2' if f=='$past' and r.random()<.3 else ''})",v.w if f in("$past","$sampled") else 1,v.s and f in("$past","$sampled"),lambda e,W,S:0))
                if pa:
                    old=m.rd; m.rd=lambda q,old=old,pa=pa:r.choice(pa) if q is sc and r.random()<.25 else old(q)
            ls,run=m.block(r.randint(1,4) if 'small' not in opts else r.randint(1,2),lambda:m.stmt(sc,tg,2)); se=[(edge,ck)]; m.__dict__.pop("rd",None)
            if 'messy' in opts and r.random()<.35:
                k=r.random(); e1=m.ex([v for v in [*m.inputs,*regs,*wires] if not v.dims],1)
                if k<.35: se=[(edge,ck+" iff ("+e1.t+")")]
                elif k<.7: w=m.nm("ck"); m.decl.append(f"wire {w};"); m.lines.append(f"assign {w} = {e1.t};"); se=[(r.choice(["posedge","negedge"]),w)]+([(edge,ck)] if r.random()<.3 else [])
                else: se=[("",v.name) for v in r.sample([v for v in [*m.inputs,*regs,*wires] if not v.dims],2)]
                m.lines+=[f"always @({' or '.join(' '.join(x) for x in se)}) begin",*("  "+l for l in ls),"end"]; continue
            if m.resets and r.random()<.5:
                n,act=r.choice(m.resets); se.append(("posedge" if act else "negedge",n)); vals=[]; rl=[]
                for v in own:
                    if v.dims:
                        N=1
                        for d in v.dims: N*=d
                        x=r.getrandbits(v.w) if r.random()<.3 else 0; rl.append(f"{v.name} <= '{{default: {v.w}'h{x:x}}};" if len(v.dims)==1 else "".join(f"for (int q{j} = 0; q{j} < {d}; q{j}++) " for j,d in enumerate(v.dims))+v.name+"".join(f"[q{j}]" for j in range(len(v.dims)))+f" <= {v.w}'h{x:x};"); vals.append((v.name,lambda o,N=N,x=x:[x]*N))
                    else:
                        lo,w=getattr(v,"own",(0,v.w)); x=r.getrandbits(w); rl.append((f"{v.name}[{lo+w-1}:{lo}]" if hasattr(v,"own") else v.name)+f" <= {w}'h{x:x};"); vals.append((v.name,lambda o,v=v,lo=lo,w=w,x=x:ins(o,v.w,lo,w,x)))
                def run2(e,run=run,n=n,act=act,vals=vals):
                    if e[n]==act: e["#nb"].extend(vals)
                    else: run(e)
                ls=[f"if ({'' if act else '!'}{n}) begin",*("  "+x for x in rl),"end else begin",*("  "+x for x in ls),"end"]; run=run2
            m.ff.append((se,run)); m.lines+=[f"{r.choice(['always','always_ff'])} @({' or '.join(' '.join(x) for x in se)}) begin".replace("always_ff","always") ,*("  "+l for l in ls),"end"]
        for _ in range(r.randint(1,3) if 'small' not in opts else r.randint(0,1)): wires+=(w:=m.mkcomb([*base,*wires])); m.vars+=w
        for v in [*regs,*wires]:
            if v.dims:
                N=1
                for d in v.dims: N*=d
                for a in range(min(N,16)):
                    ix=[]; q=a
                    for d in v.dims[::-1]: ix.append(q%d); q//=d
                    n=f"o_{v.name}_{a}"; m.outputs.append((n,v.w,lambda e,v=v,a=a:e[v.name][a])); m.lines.append(f"assign {n} = {v.name}"+"".join(f"[{i}]" for i in ix[::-1])+";")
            else: n=f"o_{v.name}"; m.outputs.append((n,v.w,lambda e,v=v:e[v.name])); m.lines.append(f"assign {n} = {v.name};")
    def dec(m,v): 
        if v.fields: return f"struct packed {{ {' '.join(f'logic {chr(115)+chr(105)+chr(103)+chr(110)+chr(101)+chr(100) if s else str()} [{w-1}:0] {f};' for f,lo,w,s in v.fields)} }} {v.name};"
        return f"reg {'signed ' if v.s else ''}[{v.w-1}:0] {v.name}"+"".join(f" [0:{d-1}]" for d in v.dims)+";"
    def mkvar(m,kind,mem=False):
        r=m.r; w=r.choice([1,1,2,3,4,5,8,8,8,12,16,17,32,33,40,64,65,96]) if 'loopy' not in m.opts else r.choice([3,3,2,8,40,70,80,96,128])
        if mem: v=V(m.nm("m"),min(w,40),r.random()<.2,r.choice([(4,),(8,),(5,),(16,),(2,3),(4,2),(64,)]),"mem"); return v
        v=V(m.nm(kind[0]),w,r.random()<.3)
        if kind!="in" and r.random()<.12:
            at=0; fs=[]
            for j in range(r.randint(2,4))[::-1]: fw=r.randint(1,9); fs.append((f"f{j}",at,fw,r.random()<.3)); at+=fw
            v.fields=fs[::-1]; v.w=at; v.s=False
        return v
    def func(m):
        r=m.r; ps=[V(m.nm("p"),r.choice([1,4,8,16,33]),r.random()<.3) for _ in range(r.randint(1,3))]; w=r.choice([1,4,8,20,40]); f=Func(m.nm("fn"),w,r.random()<.3,ps,[]); me=V(f.name,w,f.s); lo=V(m.nm("l"),r.choice([3,8]),False); f.locs=[(lo,0)]
        ls,f.body=m.block(r.randint(1,3),lambda:m.stmt([*ps,lo],[([me],False),([lo],False),([me],False)],2,False,True)); x=asg(e0:=m.ex(ps,1),w); b=f.body
        def body(e): e[f.name]=x(e); b(e)
        f.body=body; ls=[l if l.strip()!="return;" else l.replace("return;",f"return {f.name};") for l in ls]
        m.decl+=[f"function automatic {'signed ' if f.s else ''}[{w-1}:0] {f.name}({', '.join('input '+('signed ' if p.s else '')+f'[{p.w-1}:0] {p.name}' for p in ps)});",f"  reg [{lo.w-1}:0] {lo.name};",f"  {lo.name} = 0;",f"  {f.name} = {e0.t};",*("  "+l for l in ls),"endfunction"]; m.funcs.append(f)
    def mkcomb(m,sc):
        r=m.r
        if r.random()<.4:
            v=m.mkvar("wire"); x=m.ex(sc); f=asg(x,v.w); d=m.dec(v).replace("reg","wire",1); m.decl.append(d); m.lines.append(f"assign {v.name} = {x.t};"); m.comb.append(lambda e:e.__setitem__(v.name,f(e))); return [v]
        vs=[m.mkvar("wire") for _ in range(r.randint(1,2))]; pre=[]; fs=[]
        if r.random()<.2: v=m.mkvar("wire",True); vs.append(v)
        m.decl+=[m.dec(v) for v in vs]
        for v in vs:
            if 'messy' in m.opts and r.random()<.3: continue
            if v.dims:
                N=1
                for d in v.dims: N*=d
                x=m.num(v.w); f=asg(x,v.w); pre.append("".join(f"for (int q{j} = 0; q{j} < {d}; q{j}++) " for j,d in enumerate(v.dims))+v.name+"".join(f"[q{j}]" for j in range(len(v.dims)))+f" = {x.t};"); fs.append((v.name,lambda e,f=f,N=N:[f(e)]*N))
            else: x=m.ex(sc,1); f=asg(x,v.w); pre.append(f"{v.name} = {x.t};"); fs.append((v.name,f))
        ls,run=m.block(r.randint(1,3),lambda:m.stmt([*sc,*vs],[(vs,False)],2))
        def go(e):
            for n,f in fs: e[n]=f(e)
            run(e)
        m.comb.append(go); m.lines+=[r.choice(["always @* begin","always_comb begin"]),*("  "+l for l in pre+ls),"end"]; return vs
    def text(m):
        if 'messy' in m.opts:
            for v in m.vars:
                if v.name[0]=='r' and v.name[1:].isdigit() and random.Random(m.name+v.name).random()<.3: m.lines.append(f"initial {v.name} = {v.w}'h{random.Random(m.name+v.name+'x').getrandbits(v.w):x};")
        ports=[f"input {c}" for c in m.clocks]+[f"input {n}" for n,_ in m.resets]+[f"input {'signed ' if v.s else ''}[{v.w-1}:0] {v.name}" for v in m.inputs]+[f"output [{w-1}:0] {n}" for n,w,_ in m.outputs]
        return f"module {m.name}(\n  "+",\n  ".join(ports)+");\n"+"\n".join("  "+l for l in m.decl+m.lines)+"\nendmodule\n"
    # ---- run
    def start(m):
        e=m.env={}
        for v in m.vars:
            N=1
            for d in v.dims: N*=d
            e[v.name]=[0]*N if v.dims else 0
        for c in m.clocks: e[c]=0
        for n,_ in m.resets: e[n]=0
        e["#nb"]=[]; m.last={s:0 for se,_ in m.ff for _,s in se}; m.react()
    def react(m):
        e=m.env
        for _ in range(50):
            for f in m.comb: f(e)
            now={s:e[s] for s in m.last}; hit=[run for se,run in m.ff if any(m.last[s]!=now[s] and now[s]==(ed=="posedge") for ed,s in se)]; m.last=now
            if not hit: return
            for run in hit: run(e)
            nb,e["#nb"]=e["#nb"],[]
            for n,fn in nb: e[n]=fn(e[n])
        raise RuntimeError("no end")
    def set(m,**k): m.env.update(k); m.react()
    def outs(m): return {n:f(m.env) for n,w,f in m.outputs}


def make(r, name):
    m = Module(name, r); return m.text(), {c: tuple(x) for c, x in m.clocks.items()}
