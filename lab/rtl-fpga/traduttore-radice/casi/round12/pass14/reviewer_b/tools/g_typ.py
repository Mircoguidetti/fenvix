"""typed programs: random nested packed structs/unions/enums, ranges ascending or with an offset, unpacked arrays of them; lvalues that walk the type; case variants, foreach, repeat, do while; tasks and
functions with output and inout slices, default and named arguments; ports of struct type, instances with ports of other widths and with concatenations on the outputs"""
class G:
    def __init__(s,r,name): s.r=r; s.name=name; s.types=[]; s.td=[]; s.n=0
    def nm(s,p): s.n+=1; return f"{p}{s.n}"
    def rng(s,n):
        r=s.r; lo=r.choice([0,0,0,0,1,3,-2]); return (lo+n-1,lo) if r.random()<.75 else (lo,lo+n-1)
    # a type: ("v",width,signed,l,rr) | ("p",n,l,rr,elem) | ("s",name,[(f,t)]) | ("e",name,vals)
    def w(s,t):
        if t[0]=="v": return t[1]
        if t[0]=="p": return t[1]*s.w(t[4])
        if t[0]=="s": return sum(s.w(x) for _,x in t[2])
        if t[0]=="un": return s.w(t[2][0][1])
        if t[0]=="e": return t[3]
    def vec(s,m=20):
        n=s.r.choice([1,2,3,4,5,7,8,8,9,13,16,17,m]); l,rr=s.rng(n); return ("v",n,s.r.random()<.3,l,rr)
    def ty(s,d=0):
        r=s.r; k=r.random()
        if s.types and k<.35: return r.choice(s.types)
        if d<2 and k<.55:
            f=[(f"f{i}",s.ty(d+1)) for i in range(r.randint(2,4))]; t=("s",s.nm("st_t"),f); s.td.append(f"typedef struct packed {'{'} "+" ".join(s.decl(x,n)+";" for n,x in f)+f" {'}'} {t[1]};"); s.types.append(t); return t
        if d<2 and k<.62:
            a=s.ty(d+1); w=s.w(a); t=("un",s.nm("un_t"),[("a",a),("b",("v",w,False,w-1,0))]); s.td.append("typedef union packed { "+" ".join(s.decl(x,n)+";" for n,x in t[2])+f" {'}'} {t[1]};"); s.types.append(t); return t
        if k<.7:
            w=r.randint(2,4); v=r.sample(range(1<<w),min(1<<w,r.randint(2,6))); t=("e",s.nm("en_t"),[(s.nm("E"),x) for x in v],w); s.td.append(f"typedef enum logic [{w-1}:0] {'{'}"+",".join(f"{n}={w}'d{x}" for n,x in t[2])+f"{'}'} {t[1]};"); s.types.append(t); return t
        if d<2 and k<.85:
            e=s.ty(d+1); 
            n=r.choice([2,2,3,4,4]); l,rr=s.rng(n); return ("p",n,l,rr,e)
        return s.vec()
    def decl(s,t,name):
        if t[0]=="v": return f"logic {'signed ' if t[2] else ''}[{t[3]}:{t[4]}] {name}"
        dims=""
        while t[0]=="p": dims+=f"[{t[2]}:{t[3]}]"; t=t[4]
        if t[0]=="v": return f"logic {'signed ' if t[2] else ''}{dims}[{t[3]}:{t[4]}] {name}"
        return f"{t[1]} {dims} {name}"
    def idx(s,l,rr,n,w=1):
        """an index in the range [l:rr] of n places"""
        r=s.r; lo=min(l,rr); k=r.random()
        if k<.4: return str(r.randrange(lo,lo+n-w+1))
        if s.loops and k<.6:
            v,m=r.choice(s.loops); return f"({lo}+{v}%{n-w+1})" if m>n-w+1 or True else v
        b=(n-w+1).bit_length()-1
        if b==0: return str(lo)
        return f"({lo}+32'({r.choice(s.bits)}[{b-1}:0]))"
    def walk(s,t,name,lv=False,deep=0):
        """(text, type) a piece of name"""
        r=s.r
        if t[0] in("s","un") and r.random()<.75: f,x=r.choice(t[2]); return s.walk(x,f"{name}.{f}",lv)
        if t[0]=="p" and r.random()<.85:
            if t[1]>2 and r.random()<.15: a=s.idx(t[2],t[3],t[1],2); return f"{name}[{a} +: 2]",("x",2*s.w(t[4]),False)
            return s.walk(t[4],f"{name}[{s.idx(t[2],t[3],t[1])}]",lv)
        if t[0]=="v" and t[1]>1 and r.random()<.35:
            n=t[1]; k=r.random()
            if k<.4: return f"{name}[{s.idx(t[3],t[4],n)}]",("x",1,False)
            w=r.randint(1,n-1); lo=min(t[3],t[4])
            if k<.7: a=r.randrange(lo,lo+n-w+1); return (f"{name}[{a+w-1}:{a}]" if t[3]>t[4] else f"{name}[{a}:{a+w-1}]"),("x",w,False)
            i=s.idx(t[3],t[4],n,w); return (f"{name}[{i} +: {w}]" if r.random()<.6 else f"{name}[{i}+{w-1} -: {w}]"),("x",w,False)
        return name,t
    def leaf(s):
        r=s.r; v,t=r.choice(s.reads); a=s.arr.get(v)
        if a: v=f"{v}[{s.idx(a[0],a[1],abs(a[0]-a[1])+1)}]"
        return s.walk(t,v)[0]
    def ex(s,d=0):
        r=s.r; k=r.random()
        if d>2 or k<.3: return s.leaf() if r.random()<.85 else r.choice([f"{r.randint(2,40)}'d{r.randrange(4)}","'1","1","-1","8'sh9c","3'sb101",f"{r.choice(s.reads)[0]}" if 0 else "7"])
        if k<.55: return f"({s.ex(d+1)} {r.choice(['+','-','*','&','|','^','~^','&','|','^'])} {s.ex(d+1)})"
        if k<.62: return f"({s.ex(d+1)} {r.choice(['<<','>>','>>>','<<<'])} {r.choice(s.bits)}[{r.randrange(4)}:0])"
        if k<.70: return f"({s.co(d+1)} ? {s.ex(d+1)} : {s.ex(d+1)})"
        if k<.75: return f"{{{s.sz(d+1)}, {s.sz(d+1)}}}"
        if k<.79: return f"{{{r.randint(1,3)}{{{s.sz(d+1)}}}}}"
        if k<.83: return f"$signed({s.sz(d+1)})"
        if k<.86: return f"$unsigned({s.sz(d+1)})"
        if k<.89: return f"{r.choice([3,8,16,33,64])}'({s.ex(d+1)})"
        if k<.92: return f"{r.choice(['~','-','~','^','&','|','~|','!'])}({s.ex(d+1)})"
        if k<.94: return f"$countones({s.sz(d+1)})"
        if k<.96 and s.funcs: f=r.choice(s.funcs); return f"{f}({s.ex(d+1)}{r.choice(['',', '+s.ex(d+1),', .y('+s.ex(d+1)+')'])})"
        return s.co(d+1)
    def sz(s,d): 
        r=s.r; return s.leaf() if r.random()<.7 else f"{r.choice([1,4,9,16,31,34])}'({s.ex(d+1)})"
    def co(s,d=0):
        r=s.r; k=r.random()
        if k<.3: return f"{r.choice(s.bits)}[{r.randrange(8)}]"
        if k<.6: return f"({s.ex(d+1)} {r.choice(['==','!=','<','>=','>','<='])} {s.ex(d+1)})"
        if k<.7: return f"({s.co(d+1)} {r.choice(['&&','||'])} {s.co(d+1)})"
        if k<.78: return f"({s.sz(d+1)} inside {{{r.randrange(40)}, [{r.randrange(4)}:{r.randrange(4,30)}]}})"
        if k<.83: n=r.choice([4,6]); return f"({{{n}'({s.ex(d+1)})}} "+r.choice(["==? X","!=? X","inside {X}"]).replace("X",f"{n}'b"+"".join(r.choice("01?") for _ in range(n)))+")" 
        return f"({r.choice(['|','&','^','!'])}{s.sz(d+1)})"
    def lv(s,op):
        r=s.r; v,t=r.choice(s.wr); a=s.arr.get(v); n=v
        if a: n=f"{v}[{s.idx(a[0],a[1],abs(a[0]-a[1])+1)}]"
        x,xt=s.walk(t,n,True); s.isenum=xt; return x,xt
    def asg(s,op):
        r=s.r; x,t=s.lv(op); e=s.ex()
        if t[0]=="e": e=f"{t[1]}'({e})"
        if t[0]=="s" and r.random()<.5: e=t[1]+"'{"+", ".join(f"{f}: "+(f"{y[1]}'({s.ex(1)})" if y[0]=="e" else s.ex(1) if y[0]!="s" else f"{y[1]}'({s.ex(1)})") for f,y in t[2])+"}" if not any(y[0] in("un","p") for _,y in t[2]) else e
        if r.random()<.08 and op=="=" and t[0] in("v","x"): return f"{x} {r.choice(['+=','^=','-=','|=','>>=','<<='])} {e if r.random()<.5 else '3'};"
        if r.random()<.08:
            y,yt=s.lv(op)
            if x.split("[")[0].split(".")[0]!=y.split("[")[0].split(".")[0] and yt[0]!="e" and t[0]!="e": return f"{{{x}, {y}}} {op} {e};"
        return f"{x} {op} {e};"
    def st(s,op,d=0):
        r=s.r; k=r.random()
        if d>2 or k<.42: return s.asg(op)
        b=lambda: "begin "+" ".join(s.st(op,d+1) for _ in range(r.randint(1,2)))+" end"
        if k<.6: return f"if ({s.co()}) {b()}"+(f" else {b()}" if r.random()<.6 else "")
        if k<.78:
            v=r.choice(s.bits); w=r.randint(2,3); kind=r.choice(["case","unique case","unique0 case","priority case","casez","case"]); 
            pat=lambda: f"{w}'b"+"".join(r.choice("01?" if kind=="casez" else "01") for _ in range(w))
            its=" ".join(f"{', '.join(pat() for _ in range(r.randint(1,2)))}: {b()}" for _ in range(r.randint(2,5)))
            if r.random()<.2: return f"case (1'b1) "+" ".join(f"{s.co()}: {b()}" for _ in range(3))+" endcase"
            return f"{kind} ({v}[{w-1}:0]) {its}"+(f" default: {b()}" if r.random()<.6 else "")+" endcase"
        i=s.nm("i"); n=r.randint(2,5)
        if k<.9:
            s.loops.append((i,n)); x=b(); s.loops.pop(); j=f"if ({s.co()}) {r.choice(['break','continue'])}; " if r.random()<.3 else ""
            return f"for (int {i} = 0; {i} < {n}; {i}++) begin {j}{x} end"
        if k<.95: return f"repeat ({r.randint(2,3)}) {b()}"
        return s.asg(op)
def make(name,r):
    s=G(r,name); s.loops=[]; s.funcs=[]; s.arr={}
    s.bits=["a","b","c"]; ports=[("a",("v",8,False,7,0)),("b",("v",8,True,7,0)),("c",("v",16,False,15,0)),("e",("v",40,False,39,0))]
    base=[*ports]; pt=s.ty(); ports.append(("pi",pt)); base.append(("pi",pt)); regs=[]; body=[]
    for _ in range(r.randint(2,4)):
        t=s.ty(); n=s.nm("q"); regs.append((n,t))
        if r.random()<.3 : k=r.choice([2,3,4]); l,rr=s.rng(k); l,rr=(l+2,rr+2) if min(l,rr)<0 else (l,rr); s.arr[n]=(l,rr)
    dc=lambda n,t: s.decl(t,n)+(f"[{s.arr[n][0]}:{s.arr[n][1]}]" if n in s.arr else "")+";"
    s.reads=base; fn=[]
    for k in range(r.randint(0,2)):
        f=s.nm("f"); w=r.choice([5,8,16,33]); keep=s.reads,s.bits,s.arr; s.reads=[("x",("v",9,True,8,0)),("y",("v",6,False,5,0))]; s.bits=["x"]; s.arr={}; s.wr=[(f,("v",w,False,w-1,0))]
        fn.append(f"function automatic logic {r.choice(['','signed '])}[{w-1}:0] {f}(input logic signed [8:0] x, input logic [5:0] y = 6'd{r.randrange(64)}); {f} = {s.ex(1)}; {s.st('=')} {r.choice(['','return '+f+' ^ '+s.ex(2)+';'])} endfunction"); s.reads,s.bits,s.arr=keep; s.funcs.append(f)
    body+=fn; wires=[]
    for k in range(r.randint(1,3)):
        t=s.ty(); n=s.nm("w"); s.reads=base+regs+wires; s.wr=[(n,t)]; e=s.ex()
        body.append(dc(n,t)); init=f"{n} = {t[1]}'({e});" if t[0] in("e","s","un") else f"{n} = {e};"
        body.append(f"always_comb begin {init} "+" ".join(s.st("=") for _ in range(r.randint(0,3)))+" end"); wires.append((n,t))
    for n,t in regs: body.append(dc(n,t))
    left=[*regs]; r.shuffle(left)
    while left:
        k=r.randint(1,2); s.wr,left=left[:k],left[k:]; s.reads=base+regs+wires; op="<="
        body.append(f"always_ff @({r.choice(['posedge clk']*4+['negedge clk'])}) begin "+" ".join(s.st(op) for _ in range(r.randint(1,4)))+" end")
    outs=[]; 
    s.reads=base+regs+wires
    if r.random()<.6:
        wi,wo=r.choice([3,8,12]),r.choice([4,8,11]); body.append(f"logic [6:0] z1; logic [3:0] z2; {name}_s #(.W({wi})) u(.clk(clk), .i({s.ex(1)}), .j({s.sz(1)}), .o({{z2[{r.randrange(4)}], z1{r.choice(['','[4:0]'])}}}), .p({r.choice(['','z2[2]' if 0 else ''])}));"); outs+=["z1","z2"]
    outs+=[n for n,_ in wires]+[n if n not in s.arr else f"{n}[{i}]" for n,_ in regs for i in (range(min(s.arr[n]),max(s.arr[n])+1) if n in s.arr else (0,))]
    sub=f"module {name}_s #(parameter W = 4, parameter int K = W*2-1)(input clk, input signed [W-1:0] i, input [K:0] j, output logic [W:0] o, output p); logic signed [K:0] t; always_ff @(posedge clk) begin t <= t + i; o <= t[K -: W] ^ j; end assign p = ^t; endmodule"
    pk=f"package {name}_p; "+"\n ".join(s.td)+" endpackage"
    po=", ".join("input "+s.decl(t,n) for n,t in ports)
    return f"//C clk=2\n{pk}\nimport {name}_p::*;\n{sub}\nmodule {name}(input clk, {po}, output logic [{max(1,len(outs))-1}:0][63:0] o, output logic [63:0] h);\n "+"\n ".join(body)+"\n"+"\n".join(f" assign o[{i}] = 64'({x});" for i,x in enumerate(outs))+f"\n assign h = {' ^ '.join(f'64{chr(39)}({x})' for x in outs)};\nendmodule\n"
