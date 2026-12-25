"""one always_comb (or a clocked process) of statements with its own evaluator, written from IEEE 1800 (11.6, 11.8): sizes, signs, contexts. run(steps) gives the values of the outputs"""
import random
M=lambda w:(1<<w)-1
def sx(v,w,s): v&=M(w); return v-(1<<w) if s and v>>(w-1)&1 else v
class G:
    def __init__(g,r,wide): g.r=r; g.v={}; g.wide=wide; g.loop=[]
    def w(g): return g.r.choice([1,2,3,4,5,7,8,8,12,16,16,17,31,32,33]+([40,63,64,65,70,96,130] if g.wide else []))
    def leaf(g):
        r=g.r
        if g.loop and r.random()<.2: return ("int",r.choice(g.loop))
        if r.random()<.25: return g.con()
        return ("v",r.choice([*g.v]))
    def con(g): r=g.r; w=r.choice([1,2,3,4,8,16,32]); s=r.random()<.3; return ("c",w,s,r.choice([0,1,M(w),1<<(w-1),r.getrandbits(w)]))
    def ex(g,d=0):
        r=g.r; k=r.random()
        if d>3 or k<.22: return g.leaf()
        e=lambda: g.ex(d+1)
        return r.choice([lambda:("b",r.choice("+-*&|^")or"+",e(),e())]*5+[lambda:("b","~^",e(),e()),lambda:("d",r.choice("/%"),e(),("b","|",e(),("c",2,True,1))),lambda:("cmp",r.choice(["<","<=",">",">=","==","!=","===","!=="]),e(),e()),lambda:("cmp",r.choice(["<",">="]),e(),e()),
          lambda:("sh",r.choice(["<<",">>",">>>","<<<"]),e(),("p",g.leaf(),r.randrange(1,7))),lambda:("sh",">>>",e(),("p",g.leaf(),r.randrange(1,4))),lambda:("?",e(),e(),e()),lambda:("?",e(),e(),e()),lambda:("cat",[e() for _ in range(r.randrange(1,4))]),lambda:("rep",r.randrange(1,4),e()),
          lambda:("u",r.choice(["~","-","+"]),e()),lambda:("u",r.choice(["~","-"]),e()),lambda:("red",r.choice(["&","|","^","~&","~|","~^","!"]),e()),lambda:("l",r.choice(["&&","||"]),e(),e()),lambda:("cast",r.choice([1,3,4,8,9,16,33]),e()),lambda:("sg",r.random()<.6,e()),lambda:("sg",True,e()),lambda:g.sel(),lambda:g.sel(),lambda:("cnt",e()),
          lambda:("in",("sg",False,e()),[g.con() for _ in range(r.randrange(1,4))])])()
    def sel(g):
        x=g.r.choice([*g.v]); w=g.v[x][0]; lo=g.r.randrange(w); 
        if w>8 and g.r.random()<.5: return ("ds",x,g.r.choice([y for y in g.v]),g.r.randrange(1,min(w-7,9)+1))
        return ("ps",x,lo,g.r.randrange(1,w-lo+1))
    # size, sign
    def ty(g,e):
        k=e[0]
        if k=="int": return 32,True
        if k=="c": return e[1],e[2]
        if k=="v": return g.v[e[1]]
        if k=="p": return e[2],False
        if k in("b","d"): a,b=g.ty(e[2]),g.ty(e[3]); return max(a[0],b[0]),a[1] and b[1]
        if k in("cmp","red","l","in"): return 1,False
        if k=="sh": return g.ty(e[2])
        if k=="?": a,b=g.ty(e[2]),g.ty(e[3]); return max(a[0],b[0]),a[1] and b[1]
        if k=="cat": return sum(g.ty(x)[0] for x in e[1]),False
        if k=="rep": return e[1]*g.ty(e[2])[0],False
        if k=="u": return g.ty(e[2])
        if k=="cast": return e[1],g.ty(e[2])[1]
        if k=="sg": return g.ty(e[2])[0],e[1]
        if k in("ps","ds"): return e[3],False
        if k=="cnt": return 32,True
    def self_(g,e,m): w,s=g.ty(e); return g.ev(e,w,s,m)
    def ev(g,e,W,S,m):
        """bits (unsigned, W wide) in a context of W bits and sign S"""
        k=e[0]; X=lambda v,w,s: sx(v,w,s)&M(W)
        if k=="int": return X(m[e[1]],32,S)
        if k=="c": return X(e[3],e[1],S)
        if k=="v": return X(m[e[1]],g.v[e[1]][0],S)
        if k=="p": w,q=g.ty(e[1]); return g.ev(e[1],max(w,e[2]),q,m)&M(e[2])
        if k=="b":
            a,b=g.ev(e[2],W,S,m),g.ev(e[3],W,S,m); o=e[1]
            return {"+":a+b,"-":a-b,"*":a*b,"&":a&b,"|":a|b,"^":a^b,"~^":~(a^b)}[o]&M(W)
        if k=="d":
            a,b=sx(g.ev(e[2],W,S,m),W,S),sx(g.ev(e[3],W,S,m),W,S)
            if b==0: m["_x"]=1; return 0
            if S and b==-1 and a==-(1<<W-1): m["_x"]=1; return 0
            q=abs(a)//abs(b); q=-q if (a<0)!=(b<0) else q; return (q if e[1]=="/" else a-q*b)&M(W)
        if k=="cmp":
            (wa,sa),(wb,sb)=g.ty(e[2]),g.ty(e[3]); w=max(wa,wb); s=sa and sb; a,b=sx(g.ev(e[2],w,s,m),w,s),sx(g.ev(e[3],w,s,m),w,s); return int({"<":a<b,"<=":a<=b,">":a>b,">=":a>=b,"==":a==b,"!=":a!=b,"===":a==b,"!==":a!=b}[e[1]])
        if k=="sh":
            a=g.ev(e[2],W,S,m); n=min(g.self_(e[3],m),4096); return {"<":a<<n,">":(sx(a,W,S) if e[1]==">>>" else a)>>n}[e[1][0]]&M(W)
        if k=="?": return g.ev(e[2] if g.self_(e[1],m) else e[3],W,S,m)
        if k=="cat":
            v=0
            for x in e[1]: v=v<<g.ty(x)[0]|g.self_(x,m)
            return v&M(W)
        if k=="rep":
            v=0; w=g.ty(e[2])[0]; y=g.self_(e[2],m)
            for _ in range(e[1]): v=v<<w|y
            return v&M(W)
        if k=="u": a=g.ev(e[2],W,S,m); return {"~":~a,"-":-a,"+":a}[e[1]]&M(W)
        if k=="red":
            a=g.self_(e[2],m); w=g.ty(e[2])[0]; o=e[1]; p=bin(a).count("1")&1; return int({"&":a==M(w),"|":a!=0,"^":p,"~&":a!=M(w),"~|":a==0,"~^":1-p,"!":a==0}[o])
        if k=="l": a,b=g.self_(e[2],m)!=0,g.self_(e[3],m)!=0; return int(a and b if e[1]=="&&" else a or b)
        if k=="cast":
            w,s=g.ty(e[2]); n=e[1]; v=g.ev(e[2],max(n,w),s,m)&M(n); return X(v,n,S and s)
        if k=="sg": w=g.ty(e[2])[0]; return X(g.self_(e[2],m),w,S and e[1])
        if k=="ps": return m[e[1]]>>e[2]&M(e[3])
        if k=="ds":
            q=g.v[e[2]]; lo=sx(m[e[2]],*q)&M(3); w=g.v[e[1]][0]
            if lo+e[3]>w: m["_x"]=1
            return m[e[1]]>>lo&M(e[3])
        if k=="cnt": return bin(g.self_(e[1],m)).count("1")&M(W)
        if k=="in": return int(any(g.ev(("cmp","==",e[1],x),1,False,m) for x in e[2]))
    def s(g,e):
        k=e[0]; s=g.s
        if k=="int": return f"32'({e[1]})"
        if k=="v": return e[1]
        if k=="c": return f"{e[1]}'{'s' if e[2] else ''}h{e[3]:x}"
        if k=="p": return f"({e[2]}'(({s(e[1])})))"
        if k in("b","d","cmp","sh","l"): return f"({s(e[2])} {e[1]} {s(e[3])})"
        if k=="?": return f"({s(e[1])} ? {s(e[2])} : {s(e[3])})"
        if k=="cat": return "{"+", ".join(map(s,e[1]))+"}"
        if k=="rep": return "{%d{%s}}"%(e[1],s(e[2]))
        if k in("u","red"): return f"({e[1]} {s(e[2])})"
        if k=="cast": return f"{e[1]}'({s(e[2])})"
        if k=="sg": return f"{'$signed' if e[1] else '$unsigned'}({s(e[2])})"
        if k=="ps": return f"{e[1]}[{e[2]+e[3]-1}:{e[2]}]"
        if k=="ds": return f"{e[1]}[{{3'({e[2]})}} +: {e[3]}]"
        if k=="cnt": return f"32'($countones({s(e[1])}))"
        if k=="in": return f"({s(e[1])} inside {{{', '.join(map(s,e[2]))}}})"
    def st(g,d=0):
        r=g.r; k=r.random(); t=r.choice(g.t)
        if d<3 and k<.2: return ("if",g.ex(1),g.bl(d+1),g.bl(d+1) if r.random()<.6 else None)
        if d<3 and k<.28: return ("case",g.ex(2),[([g.ex(3) for _ in range(r.randrange(1,3))],g.bl(d+1)) for _ in range(r.randrange(1,4))],g.bl(d+1),r.random()<.5)
        if d<2 and k<.4:
            i=f"i{len(g.loop)}"; g.loop.append(i); b=g.bl(d+1); b.insert(r.randrange(len(b)+1),("brk",r.choice(["break","continue"]),g.ex(2))) if r.random()<.6 else 0; g.loop.pop(); return ("for",i,r.randrange(1,5),b,r.random()<.3)
        if k<.55: w=g.v[t][0]; lo=r.randrange(w); return ("sp",t,lo,r.randrange(1,w-lo+1),g.ex())
        if k<.63: return ("op",t,r.choice(["+","-","*","&","|","^","<<",">>",">>>"]),g.ex(2))
        if k<.68: return ("inc",t,r.choice(["++","--"]))
        if k<.75: a,b=r.sample(g.t,2); return ("cc",a,b,g.ex())
        return ("=",t,g.ex())
    def bl(g,d): return [g.st(d) for _ in range(g.r.randrange(1,4))]
    def ass(g,m,t,e): w,s=g.v[t]; a,sa=g.ty(e); W=max(w,a); m[t]=g.ev(e,W,sa,m)&M(w)
    def run(g,b,m):
        for x in b:
            k=x[0]
            if k=="=": g.ass(m,x[1],x[2])
            elif k=="sp": e=x[4]; a,sa=g.ty(e); v=g.ev(e,max(a,x[3]),sa,m)&M(x[3]); m[x[1]]=m[x[1]]&~(M(x[3])<<x[2])|v<<x[2]
            elif k=="op": g.ass(m,x[1],("sh" if x[2][0] in "<>" else "b",x[2],("v",x[1]),x[3]))
            elif k=="inc": m[x[1]]=(m[x[1]]+(1 if x[2]=="++" else -1))&M(g.v[x[1]][0])
            elif k=="cc":
                wa,wb=g.v[x[1]][0],g.v[x[2]][0]; a,sa=g.ty(x[3]); v=g.ev(x[3],max(a,wa+wb),sa,m)&M(wa+wb); m[x[1]]=v>>wb; m[x[2]]=v&M(wb)
            elif k=="if":
                c=g.self_(x[1],m); q=g.run(x[2],m) if c else g.run(x[3],m) if x[3] else None
                if q: return q
            elif k=="case":
                T=[g.ty(x[1])]+[g.ty(c) for cs,_ in x[2] for c in cs]; w=max(a for a,_ in T); s=all(b for _,b in T); v=g.ev(x[1],w,s,m); q=None
                for cs,bb in x[2]:
                    if any(g.ev(c,w,s,m)==v for c in cs): q=g.run(bb,m); break
                else: q=g.run(x[3],m)
                if q: return q
            elif k=="for":
                for i in (reversed(range(x[2])) if x[4] else range(x[2])):
                    m[x[1]]=i
                    if g.run(x[3],m)=="break": break
            elif k=="brk" and g.self_(x[2],m): return x[1]
    def tx(g,b,p="  "):
        L=[]; s=g.s
        for x in b:
            k=x[0]
            if k=="=": L.append(f"{x[1]} = {s(x[2])};")
            elif k=="sp": L.append(f"{x[1]}[{x[2]+x[3]-1}:{x[2]}] = {s(x[4])};")
            elif k=="op": L.append(f"{x[1]} {x[2]}= {s(x[3])};")
            elif k=="inc": L.append(f"{x[1]}{x[2]};")
            elif k=="cc": L.append(f"{{{x[1]}, {x[2]}}} = {s(x[3])};")
            elif k=="if": L.append(f"if ({s(x[1])}) begin\n{g.tx(x[2],p+'  ')}\n{p}end"+(f" else begin\n{g.tx(x[3],p+'  ')}\n{p}end" if x[3] else ""))
            elif k=="case": L.append(f"case ({s(x[1])})\n"+"\n".join(f"{p}  {', '.join(map(s,cs))}: begin\n{g.tx(bb,p+'    ')}\n{p}  end" for cs,bb in x[2])+f"\n{p}  default: begin\n{g.tx(x[3],p+'    ')}\n{p}  end\n{p}endcase")
            elif k=="for": L.append((f"for (int {x[1]} = {x[2]-1}; {x[1]} >= 0; {x[1]}--)" if x[4] else f"for (int {x[1]} = 0; {x[1]} < {x[2]}; {x[1]}++)")+f" begin\n{g.tx(x[3],p+'  ')}\n{p}end")
            elif k=="brk": L.append(f"if ({s(x[2])}) {x[1]};")
        return "\n".join(p+l for l in L)
def build(name,r):
    g=G(r,r.random()<.4); g.i=[f"a{k}" for k in range(4)]; g.t=[f"v{k}" for k in range(r.randrange(3,6))]
    for x in g.i+g.t: g.v[x]=(g.w(),r.random()<.4)
    g.b=[("=",t,("v",g.i[k%4])) for k,t in enumerate(g.t)]+[g.st() for _ in range(r.randrange(3,9))]
    T=lambda x: f"logic {'signed ' if g.v[x][1] else ''}[{g.v[x][0]-1}:0]"
    how=r.randrange(3); body=g.tx(g.b); outs=", ".join(f"output {T(t)} o{t}" for t in g.t); dec="".join(f" {T(t)} {t};" for t in g.t); lhs="".join(f" o{t} {'<=' if how==1 else '='} {t};" for t in g.t)
    head="always_comb" if how!=1 else "always_ff @(posedge clk)"
    if how==2: text=f"module {name}(input clk, {', '.join(f'input {T(x)} {x}' for x in g.i)}, {outs});\n task automatic go({', '.join(f'output {T(t)} {t}' for t in g.t)});\n{body}\n endtask\n{dec}\n always_comb begin go({', '.join(g.t)});{lhs} end\nendmodule\n"
    else: text=f"module {name}(input clk, {', '.join(f'input {T(x)} {x}' for x in g.i)}, {outs});\n{dec}\n {head} begin\n{body}\n {lhs}\n end\nendmodule\n"
    return g,text
def make(name,r): return build(name,r)[1]
