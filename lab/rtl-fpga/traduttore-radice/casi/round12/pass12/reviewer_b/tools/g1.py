"""random circuits in the style of real code: packed structs, unions, ascending and shifted ranges, arrays, functions, tasks, instances with parameters, enables, resets, derived clocks"""
import random
class G:
    def __init__(s,n,r): s.n,s.r=n,r; s.k=0; s.types=[]; s.funcs=[]; s.subs=[]
    def new(s,p="v"): s.k+=1; return f"{p}{s.k}"
    def rng(s,w):
        r=s.r; c=r.random()
        if c<.7: return f"[{w-1}:0]",0,False
        if c<.85: o=r.choice([1,4,8]); return f"[{w-1+o}:{o}]",o,False
        return f"[0:{w-1}]",0,True
    def var(s,name=None):
        """(name, kind, info): bits of a new variable"""
        r=s.r; n=name or s.new(); c=r.random()
        if c<.5:
            w=r.choice([1,1,2,4,8,8,16,32,33,40,64,70,96,128]) ; t,o,a=s.rng(w); sg=r.random()<.2
            return dict(n=n,k="v",w=w,o=o,a=a,d=f"logic {'signed ' if sg else ''}{t if w>1 else ''} {n}")
        if c<.65:
            e=r.choice([2,4,8]); w=r.choice([3,4,8,8,17,32]); t,o,a=s.rng(w); up=r.random()<.3
            return dict(n=n,k="p",w=w*e,e=e,ew=w,o=o,a=a,d=f"logic [{'0:'+str(e-1) if up else str(e-1)+':0'}]{t} {n}")
        if c<.8:
            t=r.choice(s.types); return dict(n=n,k="s",w=t["w"],t=t,d=f"{t['n']} {n}")
        e=r.choice([2,4,8]); w=r.choice([1,5,8,16,32,65]); 
        return dict(n=n,k="m",w=0,e=e,ew=w,o=0,a=False,d=f"logic [{w-1}:0] {n} {r.choice([f'[{e}]',f'[0:{e-1}]',f'[{e-1}:0]'])}")
    def mktypes(s):
        r=s.r; out=[]
        for i in range(r.randint(2,3)):
            n=f"{s.n}_t{i}"; fs=[]; w=0
            for j in range(r.randint(2,5)):
                if out and r.random()<.3: t=r.choice(out); fs.append((f"f{j}",t["w"],t,f"{t['n']} f{j};")); w+=t["w"]
                else:
                    x=r.choice([1,2,3,4,8,12,16,32]); sg=r.random()<.2; fs.append((f"f{j}",x,None,f"logic {'signed ' if sg else ''}[{x-1}:0] f{j};")); w+=x
            out.append(dict(n=n,w=w,f=fs,d=f"typedef struct packed {{ {' '.join(f[3] for f in fs)} }} {n};"))
        s.types=out
    # reads
    def idx(s,n,d): 
        """an index from 0 to n-1, n a power of 2"""
        r=s.r; b=n.bit_length()-1
        if r.random()<.35 or b==0: return str(r.randrange(n))
        x=s.rd(d-1) if d>0 else None
        return f"{b}'({x or r.choice(s.small)})"
    def leaf(s): 
        r=s.r; v=r.choice(s.vis); return s.sel(v,0)
    def sel(s,v,d):
        r=s.r; n=v["n"]; k=v["k"]
        if k=="m":
            x=f"{n}[{s.idx(v['e'],d)}]"
            return x if v["ew"]<8 or r.random()<.6 else f"{x}[{r.randrange(v['ew']-4)}+:{r.choice([1,3,4])}]"
        if k=="s":
            t=v["t"]; x=n
            while t and r.random()<.8: f=r.choice(t["f"]); x+="."+f[0]; w=f[1]; t=f[2]
            return x
        if k=="p" and r.random()<.7:
            x=f"{n}[{s.idx(v['e'],d)}]"; return x if v["ew"]&(v["ew"]-1) or r.random()<.7 else f"{x}[{v['o']}+{s.idx(v['ew'],d)}]"
        if k=="v" and v["w"]>1 and r.random()<.35:
            w=v["w"]
            if w&(w-1)==0 and r.random()<.6: return f"{n}[{v['o']}+{s.idx(w,d)}]"
            if w>=8:
                pw=r.choice([1,2,4]); a=r.randrange(w-pw+1)
                if w&(w-1)==0 and r.random()<.5: return f"{n}[{v['o']}+{s.idx(w//pw,d)}*{pw}+:{pw}]"
                a+=v["o"]; return f"{n}[{a}:{a+pw-1}]" if v["a"] else r.choice([f"{n}[{a+pw-1}:{a}]",f"{n}[{a+pw-1}-:{pw}]"])
        return n
    def rd(s,d):
        r=s.r
        if d<=0:
            return s.leaf() if r.random()<.8 else r.choice([f"{w}'d{r.getrandbits(min(w,30))}" for w in (1,3,8,16,32)]+["-5","8'shf0","32'h80000001","5"])
        c=r.random(); a=lambda: s.rd(d-1)
        if c<.12: return s.leaf()
        if c<.42: return f"({a()} {r.choice(['+','-','&','|','^','~^','+','^','*'])} {a()})"
        if c<.52: return f"({a()} {r.choice(['==','!=','<','>','<=','>=','===','&&','||'])} {a()})"
        if c<.60: return f"({a()} {r.choice(['<<','>>','>>>','<<<'])} {r.choice([str(r.randrange(9)),s.idx(8,d-1),s.idx(32,d-1)])})"
        if c<.70: return f"({a()} ? {a()} : {a()})"
        if c<.77: return f"({r.choice(['~','-','!','|','&','^','~|','~&'])}{a()})"
        if c<.83: return "{"+", ".join(s.siz(d-1) for _ in range(r.randint(2,3)))+"}"
        if c<.86: return "{"+f"{r.randint(2,4)}{{{s.siz(d-1)}}}"+"}"
        if c<.90: return f"{r.choice(['$signed','$unsigned'])}({s.siz(d-1)})"
        if c<.93: return f"{r.choice([3,8,20,33,64])}'({a()})"
        if c<.95: return f"({s.siz(d-1)} inside {{{r.randrange(9)}, [{r.randrange(4)}:{r.randrange(4,20)}], 8'b10?1_??00}})"
        if c<.96: return f"{r.choice(['$countones','$onehot','$onehot0'])}({s.siz(d-1)})"
        if c<.97: w=r.choice([8,16,40]); return f"{w}'({{<<"+r.choice(["","4 ","3 "])+"{"+f"{w}'({s.rd(d-1)})"+"}})"
        if s.funcs:
            f=r.choice(s.funcs); return f"{f[0]}({', '.join(a() for _ in range(f[1]))})"
        return a()
    def siz(s,d):
        r=s.r; 
        return s.leaf() if r.random()<.6 else f"{r.choice([2,5,8,31,32,36])}'({s.rd(d)})"
    # writes
    def lhs(s,v,d,whole=False):
        r=s.r
        if v["k"]=="m": return f"{v['n']}[{s.idx(v['e'],d)}]"
        return v["n"] if whole else s.sel(v,d)
    def stm(s,vs,op,d,ind=1,loop=False):
        r=s.r; c=r.random(); t="  "*ind
        if d<=0 or c<.4:
            v=r.choice(vs)
            if c<.03 and len(vs)>1 and v["k"]=="v":
                u=r.choice([x for x in vs if x["k"]=="v"])
                if u is not v: return f"{t}{{{v['n']}, {u['n']}}} {op} {s.rd(2)};\n"
            if op=="=" and c<.1: return f"{t}{s.lhs(v,1)} {r.choice(['+=','^=','|=','&=','-='])} {s.rd(2)};\n"
            return f"{t}{s.lhs(v,1)} {op} {s.rd(r.randint(1,3))};\n"
        b=lambda: "".join(s.stm(vs,op,d-1,ind+1,loop) for _ in range(r.randint(1,2)))
        if c<.65: return f"{t}if ({s.rd(2)}) begin\n{b()}{t}end\n"+(f"{t}else begin\n{b()}{t}end\n" if r.random()<.5 else "")
        if c<.8:
            q=r.choice(["","","unique0 ","priority "]) if 0 else ""; z=r.choice(["case","case","casez"]); n=r.randint(2,3); items=r.sample(range(8),n)
            lab=lambda i: f"3'b{i:03b}" if z=="case" or r.random()<.5 else "3'b"+"".join(r.choice([c,"?"]) for c in f"{i:03b}")
            return f"{t}{q}{z} ({s.idx(8,1)})\n"+"".join(f"{t}  {lab(i)}: begin\n{b()}{t}  end\n" for i in items)+(f"{t}  default: begin\n{b()}{t}  end\n" if r.random()<.7 else "")+f"{t}endcase\n"
        if not loop:
            i=s.new("i"); n=r.choice([2,4,4,8]); vs2=[v for v in vs if v["k"] in "mp" and v["e"]>=n]
            s.small.append(i); out=f"{t}for (int {i}=0; {i}<{n}; {i}++) begin\n"
            if vs2: v=r.choice(vs2); out+=f"{t}  {v['n']}[{i}] {op} {s.rd(2)};\n"
            out+=s.stm(vs,op,d-1,ind+1,True)
            if r.random()<.15: out+=f"{t}  if ({s.rd(1)}) {r.choice(['break','continue'])};\n"
            s.small.pop(); return out+f"{t}end\n"
        return s.stm(vs,op,0,ind,loop)
    def zero(s,v,op,t,r):
        return f"{t}{v['n']} {op} '{{default: '0}};\n" if v["k"]=="m" else f"{t}{v['n']} {op} {r.choice([chr(39)+'0',chr(39)+'1',str(r.randrange(200))])};\n"
    def func(s):
        r=s.r; n=s.new("fn"); k=r.randint(1,3); ws=[r.choice([1,8,16,32,40,70]) for _ in range(k)]; rw=r.choice([1,8,32,40,72]); old=s.vis,s.small,s.funcs
        args=[dict(n=f"p{i}",k="v",w=w,o=0,a=False) for i,w in enumerate(ws)]; loc=dict(n="q",k="v",w=rw,o=0,a=False); s.vis=args+[loc]; s.small=["p0"]; s.funcs=[]
        body=f"    q = {s.rd(0) if 0 else 'p0'};\n"+"".join(s.stm([loc]+args[:1],"=",2,2) for _ in range(r.randint(1,3))); e=s.rd(1)
        s.vis,s.small,s.funcs=old
        s.funcs.append((n,k)); return f"  function automatic logic [{rw-1}:0] {n}({', '.join(f'input logic {chr(91)}{w-1}:0{chr(93)} p{i}' for i,w in enumerate(ws))});\n    logic [{rw-1}:0] q;\n{body}    return {e};\n  endfunction\n"
def module(name,r):
    s=G(name,r); s.mktypes(); s.small=["i0","i1"]; s.vis=[]
    ins=[s.var(f"i{j}") for j in range(4)]; ins=[v if v["k"]!="m" else dict(n=v["n"],k="v",w=8,o=0,a=False,d=f"logic [7:0] {v['n']}") for v in ins]; s.vis=list(ins); s.small=[v["n"] for v in ins]
    body=""; outs=[]; decl=""
    for _ in range(r.randint(0,2)): body+=s.func()
    rst=r.choice(["","or negedge rst_n","sync"]); clks=["clk"]
    if r.random()<.3: body+="  logic cdiv;\n  always_ff @(posedge clk or negedge rst_n) if (!rst_n) cdiv <= 0; else cdiv <= ~cdiv;\n"; clks.append("cdiv")
    if r.random()<.25: body+=f"  logic gen_l; always_latch if (!clk) gen_l = {s.idx(2,1)}; wire gck = clk & gen_l;\n"; clks.append("gck")
    regs=[[s.var() for _ in range(r.randint(1,3))] for _ in range(r.randint(1,3))]
    for g in regs:
        for v in g: decl+=f"  {v['d']};\n"
        s.vis+=g
    done=[]
    for _ in range(r.randint(1,4)):   # logic, each block sees only what is before
        vs=[s.var() for _ in range(r.randint(1,2))]; decl+="".join(f"  {v['d']};\n" for v in vs)
        if len(vs)==1 and vs[0]["k"]!="m" and r.random()<.5: body+=f"  assign {vs[0]['n']} = {s.rd(3)};\n"
        else:
            b="  always_comb begin\n"+"".join(s.zero(v,"=","    ",r) for v in vs)+"".join(s.stm(vs,"=",2,2) for _ in range(r.randint(1,3)))+"  end\n"
            if r.random()<.5: s.vis+=vs; b="  always_comb begin\n"+"".join(s.zero(v,"=","    ",r) for v in vs)+"".join(s.stm(vs,"=",2,2) for _ in range(r.randint(1,3)))+"  end\n"; s.vis=s.vis[:-len(vs)]
            body+=b
        s.vis+=vs; done+=vs
    for g in regs:
        ck=r.choice(clks); e=r.choice(["posedge","posedge","negedge"]) if ck=="clk" else "posedge"; rs=r.choice(["","a","s"])
        body+=f"  always_ff @({e} {ck}{' or negedge rst_n' if rs=='a' else ''})"
        st="".join(s.stm(g,"<=",3,2) for _ in range(r.randint(1,3)))
        if rs: body+=" if (!rst_n) begin\n"+"".join(s.zero(v,"<=","    ",r) for v in g)+"  end else begin\n"+st+"  end\n"
        else: body+=" begin\n"+st+"  end\n"
    allv=[v for g in regs for v in g]+done; o=[]
    for j,v in enumerate(allv):
        if v["k"]=="m": o.append((f"o{j}",v["ew"],f"{v['n']}[{s.idx(v['e'],1)}]"))
        else: o.append((f"o{j}",v["w"],v["n"]))
    ports=["input logic clk, rst_n"]+[f"input {v['d']}" for v in ins]+[f"output logic [{w-1}:0] {n}" for n,w,_ in o]
    text="\n".join(t["d"] for t in s.types)+f"\nmodule {name}({', '.join(ports)});\n{decl}{body}"+"".join(f"  assign {n} = {x};\n" for n,_,x in o)+"endmodule\n"
    return text
if __name__=="__main__":
    import sys; print(module("m",random.Random(int(sys.argv[1]))))
