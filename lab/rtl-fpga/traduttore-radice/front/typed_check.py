"""Random circuits on packed and unpacked types, lists, streams, slices and methods, with the right values worked out here by the rules of IEEE 1800, not by a simulator: is there a remark wherever our netlist gives others?
Written by an external reader of the nineteenth reading, and kept as it was: only the way to start it, and which remarks explain a wrong value, have been changed; and 8'($countones(...)) keeps its sign.
Usage: python3 typed_check.py KIND FIRST LAST: the seeds from FIRST to LAST. KIND: logic, registers, wide (vectors up to 130 bits), or all. Exit 1 if a value is not the right one and nothing says it."""
import collections,os,random,re,shutil,sys,tempfile
from concurrent.futures import ProcessPoolExecutor
F=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,F); sys.setrecursionlimit(20000)
SAYS=("list of values","list with places","a cast to less bits","own elements","a power (**)","`inside`","default: ","divided by -1","turned round")   # the remarks on the forms that are written here: another one, as that on the resets that are active when high, does not explain a value
KINDS={"logic":{},"registers":{"SEQ":"1"},"wide":{"WIDE":"1"}}
ones=lambda w:(1<<w)-1
# ---------- types: ("v",l,r,signed) ("a",l,r,elem) packed; ("s",[(name,type)],signed,tname); ("u",l,r,elem) unpacked; 
def width(t):
    if t[0]=="v": return abs(t[1]-t[2])+1
    if t[0]=="a": return (abs(t[1]-t[2])+1)*width(t[3])
    if t[0]=="s": return sum(width(x) for _,x in t[1])
    if t[0]=="u": return (abs(t[1]-t[2])+1)*width(t[3])
def signed(t): return t[3] if t[0]=="v" else t[2] if t[0]=="s" else False
def size(t): return abs(t[1]-t[2])+1
def idx(t): return list(range(t[1],t[2]+1)) if t[1]<=t[2] else list(range(t[1],t[2]-1,-1))   # left to right
PAT=float(os.environ.get('PAT','0.1'))
class Gen:
    def __init__(s,r): s.r=r; s.types=[]; s.n=0; s.vars={}; s.body=[]; s.funcs=[]
    def decl(s,t,name):
        if t[0]=="s": return f"{t[3]} {name}"
        dims="";u=""
        while t[0]=="u": u+=f"[{t[1]}:{t[2]}]"; t=t[3]
        while t[0]=="a": dims+=f"[{t[1]}:{t[2]}]"; t=t[3]
        if t[0]=="s": return f"{t[3]} {dims} {name} {u}"
        return f"logic {'signed' if t[3] else ''} {dims}[{t[1]}:{t[2]}] {name} {u}"
    def vec(s,small=False):
        r=s.r; w=r.choice([1,2,3,4,5,8] if small else ([1,7,31,33,64,65,70,96,130] if os.environ.get('WIDE') else [1,3,4,7,8,9,12,16,31,33,40])); lo=r.choice([0,0,0,0,1,3,-2]); a,b=lo+w-1,lo
        if r.random()<.25: a,b=b,a
        return ("v",a,b,r.random()<.3)
    def packed(s,d=0):
        r=s.r; k=r.random()
        if d>1 or k<.35: return s.vec(d>0)
        if k<.65:
            n=r.choice([2,2,4,4,3]); lo=r.choice([0,0,0,1]); a,b=lo+n-1,lo
            if r.random()<.3: a,b=b,a
            e=s.packed(d+1)
            if e[0]=="v": e=(*e[:3],False)
            return ("a",a,b,e)
        s.n+=1; name=f"st{s.n}_t"; t=("s",[(f"f{i}",s.packed(d+1)) for i in range(r.randint(2,4))],r.random()<.2,name)
        s.types.append(f"typedef struct packed {'signed' if t[2] else ''} {{ "+" ".join(s.decl(x,n)+";" for n,x in t[1])+f" }} {name};"); return t
    def unpacked(s):
        r=s.r; n=r.choice([2,3,4,4]); lo=r.choice([0,0,0,1]); a,b=lo,lo+n-1
        if r.random()<.35: a,b=b,a
        return ("u",a,b,("u",0,1,s.vec(True)) if r.random()<.2 else s.packed(1))
    def var(s,t,p="v"): s.n+=1; n=f"{p}{s.n}"; s.vars[n]=t; return n
    # ---------- expressions: (text, width, signed, f(env, W, S) -> value of W bits). as in the standard: context width and sign come from outside
    def leafread(s,base=None):
        """a path inside of a readable packed variable -> (text, type, get(env)->int)"""
        r=s.r; name=base or r.choice([n for n in s.vars if n in s.ready]); t=s.vars[name]; text=name; get=lambda env,n=name:env[n]
        while t[0]=="u":
            it,iv=s.index(t); pos=idx(t); text+=f"[{it}]"; get=(lambda env,g=get,iv=iv,pos=pos:g(env)[pos.index(iv(env))]); t=t[3]
        w=width(t); off=lambda env:0; ow=w; g0=get; sel=False
        while True:
            if t[0]=="s" and r.random()<.75:
                k=r.randrange(len(t[1])); lo=sum(width(x) for _,x in t[1][k+1:]); text+="."+t[1][k][0]; t=t[1][k][1]; off=(lambda env,o=off,lo=lo:o(env)+lo); continue
            if t[0]=="a" and r.random()<.75:
                if r.random()<.3 and size(t)>2:   # slice of elements
                    p=idx(t); i=r.randrange(len(p)-1); j=r.randint(i,len(p)-1); ew=width(t[3]); lo=(len(p)-1-j)*ew; text+=f"[{p[i]}:{p[j]}]"; off=(lambda env,o=off,lo=lo:o(env)+lo); t=("a",j-i,0,t[3]); 
                    if t[1]==0: pass
                    sel="slice"; break
                it,iv=s.index(t); p=idx(t); ew=width(t[3]); text+=f"[{it}]"; off=(lambda env,o=off,iv=iv,p=p,ew=ew:o(env)+(len(p)-1-p.index(iv(env)))*ew); t=t[3]; continue
            if t[0]=="v" and r.random()<.4 and width(t)>1:
                p=idx(t); W=len(p); k=r.random()
                if k<.35: 
                    it,iv=s.index(t); text+=f"[{it}]"; off=(lambda env,o=off,iv=iv,p=p:o(env)+len(p)-1-p.index(iv(env))); t=("v",0,0,False)
                elif k<.7: i=r.randrange(W); j=r.randint(i,W-1); text+=f"[{p[i]}:{p[j]}]"; off=(lambda env,o=off,lo=W-1-j:o(env)+lo); t=("v",j-i,0,False)
                else:
                    n=r.randint(1,W); i=r.randrange(W-n+1); lowi,hii=min(p[i],p[i+n-1]),max(p[i],p[i+n-1]); up=r.random()<.5; text+=f"[{lowi if up else hii} {'+' if up else '-'}: {n}]"; off=(lambda env,o=off,lo=W-i-n:o(env)+lo); t=("v",n-1,0,False)
                sel=True
            break
        W=width(t); return text,t,(lambda env:(g0(env)>>off(env))&ones(W)),off,g0,name
    def index(s,t):
        r=s.r; p=idx(t); n=len(p); lo=min(p)
        if lo==0 and n in (2,4,8) and r.random()<.6:
            b={2:1,4:2,8:3}[n]; k=r.choice(["i1","i2","i3"][b-1:b]); return k,(lambda env,k=k:env[k])
        x=r.choice(p); return str(x),(lambda env,x=x:x)
    def lit(s):
        r=s.r; w=r.choice([1,2,3,4,8,9,16]); sg=r.random()<.4; v=r.getrandbits(w); return f"{w}'{'s' if sg else ''}{r.choice('hd') if False else 'h'}{v:x}",w,sg,(lambda env,W,S:ext(v,w,sg and S,W))
    def leaf(s):
        r=s.r
        if r.random()<.12: return s.lit()
        for _ in range(6):
            x,t,g,*_=s.leafread(); 
            if width(t)<=(200 if os.environ.get('WIDE') else 64): break
        w=width(t); sg=signed(t); return x,w,sg,(lambda env,W,S:ext(g(env),w,sg and S,W))
    def self(s,e): return lambda env:e[3](env,e[1],e[2])
    def expr(s,d=2):
        r=s.r
        if d==0 or r.random()<.15: return s.leaf()
        k=r.choice(["+","-","*","&","|","^","+","-","~","neg","?","<<",">>",">>>","cmp","cat","rep","red","cast","sgn","uns","inside","log","fn","tcast","stream","concatsel","div","mod","pow","shx","case?"])
        a=s.expr(d-1)
        if k in "+-*&|^" and len(k)==1:
            b=s.expr(d-1); w=max(a[1],b[1]); sg=a[2] and b[2]; op={"+":lambda x,y:x+y,"-":lambda x,y:x-y,"*":lambda x,y:x*y,"&":lambda x,y:x&y,"|":lambda x,y:x|y,"^":lambda x,y:x^y}[k]
            return f"({a[0]} {k} {b[0]})",w,sg,(lambda env,W,S:op(a[3](env,W,S),b[3](env,W,S))&ones(W))
        if k in("div","mod"):
            w0=r.choice([2,4,8]); sg0=r.random()<.5; v=r.randint(1,(1<<w0-1)-1 or 1); v=v if not sg0 or r.random()<.6 else -v; b=(f"{'-' if v<0 else ''}{w0}'{'s' if sg0 else ''}d{abs(v)}",w0,sg0,lambda env,W,S:v&ones(W))
            w=max(a[1],w0); sg=a[2] and sg0
            def f(env,W,S):
                x,y=a[3](env,W,S),b[3](env,W,S)
                if S: x,y=sv(x,W),sv(y,W)
                q=abs(x)//abs(y); q=-q if (x<0)!=(y<0) else q; return (q if k=="div" else x-q*y)&ones(W)
            return f"({a[0]} {'/' if k=='div' else '%'} ({b[0]}))",w,sg,f
        if k=="pow": n=r.randint(0,3); return f"({a[0]} ** {n})",a[1],a[2],(lambda env,W,S:pow(a[3](env,W,S),n)&ones(W))
        if k=="shx":
            b=s.expr(d-1); o=r.choice(["<<",">>",">>>"])
            if b[1]>5: return a
            def f(env,W,S):
                n=s.self(b)(env); x=a[3](env,W,S); return (x<<n if o=="<<" else x>>n if o==">>" or not S else sv(x,W)>>n)&ones(W)
            return f"({a[0]} {o} {b[0]})",a[1],a[2],f
        if k in("~","neg"): return f"({'~' if k=='~' else '-'}{a[0]})",a[1],a[2],(lambda env,W,S:(~a[3](env,W,S) if k=="~" else -a[3](env,W,S))&ones(W))
        if k=="?":
            c=s.expr(d-1); b=s.expr(d-1); return f"({c[0]} ? {a[0]} : {b[0]})",max(a[1],b[1]),a[2] and b[2],(lambda env,W,S:a[3](env,W,S) if s.self(c)(env) else b[3](env,W,S))
        if k in("<<",">>",">>>"):
            q=r.choice(["i1","i2","i3"]); 
            if k=="<<": f=lambda env,W,S:a[3](env,W,S)<<env[q]&ones(W)
            elif k==">>": f=lambda env,W,S:a[3](env,W,S)>>env[q]
            else: f=lambda env,W,S:(sv(a[3](env,W,S),W)>>env[q])&ones(W) if S else a[3](env,W,S)>>env[q]
            return f"({a[0]} {k} {q})",a[1],a[2],f
        if k=="cmp":
            b=s.expr(d-1); o=r.choice(["<",">","<=",">=","==","!="]); w=max(a[1],b[1]); sg=a[2] and b[2]
            def f(env,W,S):
                x,y=a[3](env,w,sg),b[3](env,w,sg)
                if sg: x,y=sv(x,w),sv(y,w)
                return int({"<":x<y,">":x>y,"<=":x<=y,">=":x>=y,"==":x==y,"!=":x!=y}[o])
            return f"({a[0]} {o} {b[0]})",1,False,f
        if k=="log": b=s.expr(d-1); o=r.choice(["&&","||"]); return f"({a[0]} {o} {b[0]})",1,False,(lambda env,W,S:int((bool(s.self(a)(env)) and bool(s.self(b)(env))) if o=="&&" else (bool(s.self(a)(env)) or bool(s.self(b)(env)))))
        if k=="cat": b=s.expr(d-1); return f"{{{a[0]}, {b[0]}}}",a[1]+b[1],False,(lambda env,W,S:s.self(a)(env)<<b[1]|s.self(b)(env))
        if k=="rep": n=r.randint(1,3); return f"{{{n}{{{a[0]}}}}}",a[1]*n,False,(lambda env,W,S:sum(s.self(a)(env)<<a[1]*i for i in range(n)))
        if k=="concatsel" and a[1]>1: m=r.randint(0,a[1]-1); l=r.randint(0,m); return f"{{{a[0]}}}[{m}:{l}]",m-l+1,False,(lambda env,W,S:s.self(a)(env)>>l&ones(m-l+1))
        if k=="red":
            o=r.choice(["&","|","^","~&","~|","~^","!"])
            def f(env,W,S):
                x=s.self(a)(env); v={"&":x==ones(a[1]),"|":x!=0,"^":bin(x).count("1")&1,"!":x==0}[o[-1]]; return int(v)^(o[0]=="~")
            return f"({o}{a[0]})",1,False,f
        if k=="cast":
            n=r.choice([1,3,4,7,8,12,33]); m=max(n,a[1]); return f"{n}'({a[0]})",n,a[2],(lambda env,W,S:ext(a[3](env,m,a[2])&ones(n),n,a[2] and S,W)) 
        if k in("sgn","uns"): return f"${'signed' if k=='sgn' else 'unsigned'}({a[0]})",a[1],k=="sgn",(lambda env,W,S:ext(s.self(a)(env),a[1],S and k=="sgn",W))
        if k=="fn": o=r.choice(["$countones","$onehot","$onehot0"]); return f"8'({o}({a[0]}))",8,o=="$countones",(lambda env,W,S:ext((lambda n:{"$countones":n&255,"$onehot":int(n==1),"$onehot0":int(n<2)}[o])(bin(s.self(a)(env)).count("1")),8,S and o=="$countones",W))
        if k=="inside" and not a[2]:
            vals=[r.getrandbits(a[1]) for _ in range(3)]; lo,hi=sorted(vals[:2]); return f"({a[0]} inside {{[{a[1]}'h{lo:x}:{a[1]}'h{hi:x}], {a[1]}'h{vals[2]:x}}})",1,False,(lambda env,W,S:int(lo<=s.self(a)(env)<=hi or s.self(a)(env)==vals[2]))
        if k=="tcast":
            st=[t for t in s.vars.values() if t[0]=="s"]
            if st: t=r.choice(st); m=max(width(t),a[1]); return f"{t[3]}'({a[0]})",width(t),t[2],(lambda env,W,S:ext(a[3](env,m,a[2])&ones(width(t)),width(t),t[2] and S,W))
        return a
    # ---------- unpacked values: list of lists
    def flat(s,t,x): return [x] if t[0]!="u" else [y for e in x for y in s.flat(t[3],e)]
    def bits(s,t,x):
        if t[0]!="u": return x
        v=0
        for e in x: v=v<<width(t[3])|s.bits(t[3],e)
        return v
    def unbits(s,t,v):
        if t[0]!="u": return v&ones(width(t))
        w=width(t[3]); n=size(t); return [s.unbits(t[3],v>>(n-1-i)*w) for i in range(n)]
    def assignable(s,t,d=2):
        """(text, f(env)) of a value for a variable of type t"""
        r=s.r
        if t[0]=="u":
            k=r.random(); same=[n for n in s.vars if n in s.ready and s.vars[n][0]=="u" and s.vars[n][3]==t[3] and size(s.vars[n])==size(t)]
            if same and k<.3: 
                n=r.choice(same)
                if r.random()<.4: m=r.choice(same); return f"i1 ? {n} : {m}",(lambda env:env[n] if env["i1"] else env[m])
                return n,(lambda env:env[n])
            if k<.6: xs=[s.assignable(t[3],1) for _ in range(size(t))]; return "'{"+", ".join(x[0] for x in xs)+"}",(lambda env:[x[1](env) for x in xs])
            if k<.8:
                x=s.assignable(t[3],1); y=s.assignable(t[3],1); p=idx(t); i=r.randrange(len(p)); return f"'{{{p[i]}: {x[0]}, default: {y[0]}}}",(lambda env:[(x if j==i else y)[1](env) for j in range(len(p))])
            x=s.assignable(t[3],1); return f"'{{{size(t)}{{{x[0]}}}}}",(lambda env:[x[1](env)]*size(t))
        if t[0]=="s" and r.random()<.5:
            fs=t[1]; k=r.random(); xs=[s.assignable(x,1) for _,x in fs]
            def f(env,xs=xs):
                v=0
                for (n,x),(_,g) in zip(fs,xs): v=v<<width(x)|g(env)
                return v
            pre=r.choice(["",t[3]])
            if k<.4: o=list(zip(fs,xs)); r.shuffle(o); return f"{pre}'{{"+", ".join(f"{n}: {x[0]}" for (n,_),x in o)+"}",f
            return f"{pre}'{{"+", ".join(x[0] for x in xs)+"}",f
        if (t[0]=="a" or t[0]=="v" and 1<width(t)<9 and t[1]>t[2]) and r.random()<PAT:   # a pattern on a packed vector
            n=size(t); el=t[3] if t[0]=="a" else ("v",0,0,False); p=idx(t); ew=width(el); k=r.random()
            join=lambda vs:sum(v<<(n-1-i)*ew for i,v in enumerate(vs))
            if k<.4: xs=[s.assignable(el,1) for _ in range(n)]; return "'{"+", ".join(x[0] for x in xs)+"}",(lambda env:join([x[1](env) for x in xs]))
            x=s.assignable(el,1); y=s.assignable(el,1)
            if k<.6 : return f"'{{default: {x[0]}}}",(lambda env:join([x[1](env)]*n))
            if k<.9: i=r.randrange(n); return f"'{{{p[i]}: {x[0]}, default: {y[0]}}}",(lambda env:join([(x if j==i else y)[1](env) for j in range(n)]))
            return f"'{{{n}{{{x[0]}}}}}",(lambda env:join([x[1](env)]*n))
        e=s.expr(d); w=width(t); W=max(w,e[1]); return e[0],(lambda env:e[3](env,W,e[2])&ones(w))
    def streamed(s):
        r=s.r; parts=[]
        for _ in range(r.randint(1,3)):
            un=[n for n in s.ready if s.vars[n][0]=="u"]
            if un and r.random()<.3: n=r.choice(un); t=s.vars[n]; parts.append((n,width(t),lambda env,n=n,t=t:s.bits(t,env[n])))
            else: x,t,g,*_=s.leafread(); parts.append((x,width(t),g))
        w=sum(p[1] for p in parts); n=r.choice([1,1,2,3,4,8,8,16]); d=r.choice(["<<","<<",">>"])
        def f(env):
            v=0
            for _,pw,g in parts: v=v<<pw|g(env)
            return turn(v,w,n) if d=="<<" else v
        return f"{{{d}{n if n>1 else ''}{{"+", ".join(p[0] for p in parts)+"}}",w,f,parts
    def stmt(s):
        r=s.r; k=r.random()
        if k<.42:
            t=s.unpacked() if r.random()<.35 else s.packed(); n=s.var(t); x,f=s.assignable(t); s.ready.append(n); 
            def go(env): env[n]=f(env)
            return f"{n} = {x};",go
        if k<.62:   # write on a path
            c=[n for n in s.ready if n[0]=="v" and s.vars[n][0]!="u"] 
            if not c: return s.stmt()
            for _ in range(5):
                n=r.choice(c); x,t,g,off,g0,_=s.leafread(n)
                if x!=n and "[" in x+"[": break
            keep=s.ready; e,f=s.assignable(t); W=width(t)
            def go(env): v=f(env); o=off(env); env[n]=env[n]&~(ones(W)<<o)|v<<o
            return f"{x} = {e};",go
        if k<.7:
            x,w,f,_=s.streamed(); tw=w+r.choice([0,0,0,0,3]); t=("v",tw-1,0,False)
            if r.random()<.3 and w%4==0 and w>4: t=("u",0,3,("v",w//4-1,0,False)); tw=w
            n=s.var(t); s.ready.append(n)
            def go(env): env[n]=s.unbits(t,f(env)<<(tw-w))
            return f"{n} = {x};",go
        if k<.77:   # unpack
            ts=[s.packed(1) for _ in range(r.randint(1,3))]; w=sum(map(width,ts)); ns=[s.var(t) for t in ts]; m=r.choice([1,2,3,4,8]); c=s.expr(1); src=f"{w}'({c[0]})"; W=max(w,c[1]); d=r.choice(["<<",">>"])
            q=s.var(("v",w-1,0,False)); s.ready+=ns+[q]
            def go(env):
                v=env[q]=c[3](env,W,c[2])&ones(w); 
                if d=="<<": v=unturn(v,w,m)
                o=w
                for n,t in zip(ns,ts): o-=width(t); env[n]=v>>o&ones(width(t))
            return f"{q} = {src}; {{{d}{m if m>1 else ''}{{{', '.join(ns)}}}}} = {q};",go
        if k<.83:   # concatenation on the left
            ts=[s.packed(1) for _ in range(r.randint(2,3))]; ns=[s.var(t) for t in ts]; w=sum(map(width,ts)); e=s.expr(); W=max(w,e[1]); s.ready+=ns
            def go(env):
                v=e[3](env,W,e[2]); o=w
                for n,t in zip(ns,ts): o-=width(t); env[n]=v>>o&ones(width(t))
            return f"{{{', '.join(ns)}}} = {e[0]};",go
        if k<.93:   # foreach / methods / compare
            un=[n for n in s.ready if s.vars[n][0]=="u"]
            if not un: return s.stmt()
            a=r.choice(un); t=s.vars[a]; j=r.random()
            if j<.35 and t[3][0]=="v":
                m=r.choice(["sum","and","or","xor"]) ; w=width(t[3]); n=s.var(("v",(w if m=="sum" else r.choice([w,w+4]))-1,0,False)); nw=width(s.vars[n]); s.ready.append(n)
                def go(env):
                    xs=env[a]; v=xs[0]
                    for x in xs[1:]: v={"sum":v+x,"and":v&x,"or":v|x,"xor":v^x}[m]
                    env[n]=ext(v&ones(w),w,t[3][3],nw)
                return f"{n} = {a}.{m}();",go
            if j<.6:
                same=[b for b in un if s.vars[b]==t or s.vars[b][3]==t[3] and size(s.vars[b])==size(t)]; b=r.choice(same); n=s.var(("v",0,0,False)); s.ready.append(n); o=r.choice(["==","!="])
                def go(env): env[n]=int((env[a]==env[b])==(o=="=="))
                return f"{n} = {a} {o} {b};",go
            if t[3][0]=="u": return s.stmt()
            n=s.var(("v",11,0,False)); s.ready.append(n); w=width(t[3])
            def go(env):
                v=0
                for i,x in zip(idx(t),env[a]):
                    v=(v*3+ext(x,w,False,max(12,w))+i)&ones(12)
                env[n]=v
            return f"{n} = 0; foreach ({a}[q]) {n} = {n} * 12'd3 + {a}[q] + 12'(q);",go
        # slice copy between unpacked
        un=[n for n in s.ready if s.vars[n][0]=="u" and size(s.vars[n])>2]
        if not un: return s.stmt()
        a=r.choice(un); t=s.vars[a]; p=idx(t); i=r.randrange(len(p)-1); j=r.randint(i+1,len(p)-1); n=j-i+1; d=("u",*r.choice([(0,n-1),(n-1,0)]),t[3]); b=s.var(d); s.ready.append(b)
        def go(env): env[b]=env[a][i:j+1]
        return f"{b} = {a}[{p[i]}:{p[j]}];",go
    def module(s,name):
        r=s.r; s.ready=[]
        ins=[("i1",1),("i2",2),("i3",3)]
        for k in range(3): n=f"a{k}"; s.vars[n]=("v",r.choice([3,31,63,64,99] if os.environ.get('WIDE') else [3,7,15,31,39])if k else 31,0,r.random()<.3); s.ready.append(n); ins.append((n,width(s.vars[n])))
        steps=[s.stmt() for _ in range(r.randint(2,5))]; outs=[n for n in s.vars if n[0]=="v"]
        s.fix=None
        if os.environ.get("CONSTIN"):
            s.fix={n:r.choice([r.getrandbits(w),r.getrandbits(w),ones(w),1<<w-1,r.getrandbits(w)&7]) for n,w in ins}
            L=[f"module {name}(input clk, "+", ".join(f"output logic [{width(s.vars[n])-1}:0] o_{n}" for n in outs)+");",f"  localparam logic i1 = {s.fix['i1']}; localparam logic [1:0] i2 = {s.fix['i2']}; localparam logic [2:0] i3 = {s.fix['i3']};"]+["  localparam "+s.decl(s.vars[f"a{k}"],f"a{k}").strip()+f" = {width(s.vars[f'a{k}'])}'h{s.fix[f'a{k}']:x};" for k in range(3)]
        else: L=[f"module {name}(input clk, input i1, input [1:0] i2, input [2:0] i3, "+", ".join("input "+s.decl(s.vars[f"a{k}"],f"a{k}") for k in range(3))+", "+", ".join(f"output logic [{width(s.vars[n])-1}:0] o_{n}" for n in outs)+");"]
        L+=["  "+t for t in s.types]+["  "+s.decl(s.vars[n],n)+";" for n in outs]
        ff=r.random()<.0
        L+=["  always_comb begin"]+["    "+x for x,_ in steps]+["  end"]
        for n in outs:
            t=s.vars[n]
            if t[0]!="u": L.append(f"  assign o_{n} = {n};")
            else:
                def pieces(t,x): return [x] if t[0]!="u" else [y for i in idx(t) for y in pieces(t[3],f"{x}[{i}]")]
                L.append(f"  assign o_{n} = {{{', '.join(pieces(t,n))}}};")
        L.append("endmodule"); s.outs=outs; s.ins=ins; s.steps=steps; return "\n".join(L)+"\n"
    def seq(s,name):
        """registers of any type, written with <= (whole, in part, under conditions), read by logic and by themselves; a reset that is synchronous or not"""
        r=s.r; s.ready=[]; ins=[("i1",1),("i2",2),("i3",3),("rst",1)]; s.fix=None
        for k in range(2): n=f"a{k}"; s.vars[n]=("v",r.choice([3,7,15,31]),0,r.random()<.3); s.ready.append(n); ins.append((n,width(s.vars[n])))
        regs=[]
        for k in range(r.randint(2,4)): n=f"s{k}"; s.vars[n]=s.unpacked() if r.random()<.35 else s.packed(); regs.append(n); s.ready.append(n)
        steps=[s.stmt() for _ in range(r.randint(0,3))]; comb=[n for n in s.vars if n[0]=="v"]; body=[]; acts=[]; resets=[]
        inside=r.random()<.5   # the temporary values are inside of the process
        for n in regs:
            t=s.vars[n]; k=r.random(); c=s.expr(1); cond=r.random()<.6
            if t[0]=="u" and k<.5:   # one element
                it,iv=s.index(t); x,f=s.assignable(t[3]); pos=idx(t)
                def act(env,new,n=n,iv=iv,f=f,pos=pos): new[n]=[*new[n]]; new[n][pos.index(iv(env))]=f(env)
                txt=f"{n}[{it}] <= {x};"
            elif t[0]!="u" and k<.5:
                x,tt,g,off,g0,_=s.leafread(n); e,f=s.assignable(tt); W=width(tt)
                def act(env,new,n=n,off=off,f=f,W=W): o=off(env); new[n]=new[n]&~(ones(W)<<o)|f(env)<<o
                txt=f"{x} <= {e};"
            else:
                x,f=s.assignable(t)
                def act(env,new,n=n,f=f): new[n]=f(env)
                txt=f"{n} <= {x};"
            if cond: txt=f"if ({c[0]}) {txt}"; act=(lambda env,new,act=act,c=c:act(env,new) if s.self(c)(env) else None)
            body.append(txt); acts.append(act); resets.append(f"{n} <= {'0' if t[0]!='u' else chr(39)+'{default: '+chr(39)+'0}' if t[3][0]!='u' else chr(39)+'{default: '+chr(39)+'{default: '+chr(39)+'0}}'};")
        order=list(range(len(regs))); r.shuffle(order); outs=regs+([] if inside else comb); ar=r.random()<.4
        L=[f"module {name}(input clk, input rst, input i1, input [1:0] i2, input [2:0] i3, "+", ".join("input "+s.decl(s.vars[f"a{k}"],f"a{k}") for k in range(2))+", "+", ".join(f"output logic [{width(s.vars[n])-1}:0] o_{n}" for n in outs)+");"]+["  "+t for t in s.types]+["  "+s.decl(s.vars[n],n)+";" for n in regs+comb]
        if not inside: L+=["  always_comb begin"]+["    "+x for x,_ in steps]+["  end"]
        L+=[f"  always_ff @(posedge clk{' or posedge rst' if ar else ''}) if (rst) begin {' '.join(resets)} end else begin"]+(["    "+x for x,_ in steps] if inside else [])+["    "+body[i] for i in order]+["  end"]
        for n in outs:
            t=s.vars[n]
            def pieces(t,x): return [x] if t[0]!="u" else [y for i in idx(t) for y in pieces(t[3],f"{x}[{i}]")]
            L.append(f"  assign o_{n} = {{{', '.join(pieces(t,n))}}};")
        L.append("endmodule"); s.outs=outs; s.ins=ins; s.state={n:s.unbits(s.vars[n],0) for n in regs}
        def run(inp):
            if ar and inp["rst"]: s.state={n:s.unbits(s.vars[n],0) for n in regs}
            env={**inp,**s.state}
            for _,g in steps: g(env)
            out={f"o_{n}":s.bits(s.vars[n],env[n]) for n in outs}; new=dict(s.state)
            if inp["rst"]: new={n:s.unbits(s.vars[n],0) for n in regs}
            else:
                for i in order: acts[i](env,new)
            s.state=new; return out
        s.run=run; return "\n".join(L)+"\n"
    def run(s,inp):
        env=dict(inp)
        for _,g in s.steps: g(env)
        return {f"o_{n}":s.bits(s.vars[n],env[n]) for n in s.outs}
def sv(v,w): return v-(1<<w) if v>>(w-1)&1 else v
def ext(v,w,sg,W):
    if W<=w: return v&ones(W)
    return sv(v,w)&ones(W) if sg else v
def turn(v,w,n):
    out=0;left=w   # slices from the right, the last one may be smaller; in order from the right
    while left>0: k=min(n,left); out=out<<k|(v&ones(k)); v>>=k; left-=k
    return out
def unturn(v,w,n):
    """{<<n{targets}} = v: the source is taken as the stream, sliced from the right and turned; 11.4.14.3"""
    return turn(v,w,n)
def one(seed,show=False):
    import tree,netlist,bench
    r=random.Random(f"typed{seed}"); g=Gen(r); name=f"t_{seed}"
    SEQ=os.environ.get('SEQ'); text=g.seq(name) if SEQ else g.module(name)
    d=tempfile.mkdtemp(prefix="ty_"); p=f"{d}/{name}.sv"; open(p,"w").write(text)
    if show: print(text)
    try:
        import signal
        signal.alarm(60)
        try:
            tree.verilator([p],name,d,[]); t=tree.load(d,([p],name,[])); clocks={"clk":(2,0)}; net,fnx=netlist.translate(t,clocks,lambda:tree.divisions([p],name,[]))[::-1]
            notes=[n for n in net.notes()]
        except (tree.Stop,tree.NoReference,netlist.Loop,RecursionError) as e: return "stop",str(e)[:200],text
        class C: pass
        ref=C(); ref.clocks=clocks; ref.now={}; side=bench.Side(ref,net,fnx,False); rr=random.Random(seed)
        for k in range(80 if SEQ else 24):
            inp={n:rr.choice([rr.getrandbits(w),rr.getrandbits(w),ones(w),0,1<<w-1]) for n,w in g.ins}; inp=g.fix or inp; (inp.update(rst=int(k<2 or rr.random()<.05)) if SEQ else None); got=(side.step if SEQ else side.outputs)({x:inp[x] for _,x,_ in fnx.ingressi if x in inp}); want=g.run(inp)
            bad=[(n,hex(got[n]),hex(want[n])) for n in want if n in got and got[n]!=want[n]]
            if bad: return ("noted" if any(x in n for n in notes for x in SAYS) else "WRONG"),f"{bad[:3]} (ours, standard) in {inp} {[n[:120] for n in notes]}",text
        return "same"+(" noted" if notes else ""),"; ".join(n[:60] for n in notes),text
    except Exception as e: return "BROKEN",f"{type(e).__name__} {e}"[:300],text
    finally: signal.alarm(0); shutil.rmtree(d,ignore_errors=True)
def start(kind):
    for k in ("SEQ","WIDE"): os.environ.pop(k,None)
    os.environ.update(KINDS[kind])
def main(kind,first,last):
    missed=0
    for name in KINDS if kind=="all" else [kind]:
        c=collections.Counter(); seeds=range(int(first),int(last)+1)
        with ProcessPoolExecutor(4,initializer=start,initargs=(name,)) as pool:
            for s,(k,x,text) in zip(seeds,pool.map(one,seeds)):
                c[k]+=1
                if k=="noted": print(f"with a remark: typed {name} {s} | {x[:900]}",flush=True)   # to be read: is it the right remark?
                if k in ("WRONG","BROKEN"): missed+=1; print(f"WITHOUT A REMARK typed {name} {s} | {k} {x[:500]} | {text}".replace("\n"," "),flush=True)
        print(f"COUNT typed {name} {dict(c)} | {sum(c.values())} circuits",flush=True)
    sys.exit(missed>0)
if __name__=="__main__": main(*sys.argv[1:4])
