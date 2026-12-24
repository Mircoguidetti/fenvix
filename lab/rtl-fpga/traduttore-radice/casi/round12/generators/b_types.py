"""random circuits: a type made of nested packed/unpacked arrays, structs, unions and enums, written and read by several processes, functions with structs, casts, streams, signed fields, non-zero and ascending ranges, tri-states, primitives, wide values"""
def make(r,name):
    typ=[]; cnt=[0]
    def rng(n):
        lo=r.choice((0,0,0,1,3,-2)); return (f"[{lo+n-1}:{lo}]" if r.random()<.65 else f"[{lo}:{lo+n-1}]"),lo
    def ty(d):
        """(name, width, access list [(suffix fn, width, signed)])"""
        x=r.random()
        if d==0 or x<.3:
            w=r.choice((1,3,4,8,13,32,33) if d else (1,3,4,8,9)); s=r.random()<.35; rg,lo=rng(w); return (f"logic {'signed ' if s else ''}{rg}",w,("v",lo,s,rg))
        if x<.62:
            fs=[ty(d-1) for _ in range(r.choice((2,3)))]; n=f"s{cnt[0]}_t"; cnt[0]+=1; un=False
            if r.random()<.2:
                w=sum(f[1] for f in fs); fs=[fs[0]] ; 
                typ.append(f"  typedef struct packed {{ {fs[0][0]} f0; }} in{n};"); 
                typ.append(f"  typedef union packed {{ logic [{fs[0][1]-1}:0] raw; in{n} s; }} {n};"); return n,fs[0][1],("u",fs[0])
            typ.append(f"  typedef struct packed {'signed ' if r.random()<.2 else ''}{{ "+" ".join(f"{f[0]} f{q};" for q,f in enumerate(fs))+f" }} {n};"); return n,sum(f[1] for f in fs),("s",fs)
        f=ty(d-1); k=r.choice((2,2,3,4)); rg,lo=rng(k); n=f"p{cnt[0]}_t"; cnt[0]+=1
        typ.append(f"  typedef {f[0]} e{n};\n  typedef e{n} {rg} {n};"); return n,k*f[1],("a",f,k,lo)
    def small(k,lo):
        """an index expression for k elements from lo"""
        c=r.random()
        if c<.5: return str(lo+r.randrange(k))
        if lo==0: return r.choice(("i","j","{1'b0,s[0]}","2'(k)"))
        return r.choice((f"$signed({{1'b0,i}})+({lo})",f"int'(j)+({lo})",f"int'(s[0])+({lo})"))
    def acc(base,t,stop=.25):
        """(text,width) of a place inside a value of type t"""
        tx=base
        while True:
            _,w,inf=t
            if inf[0]=="v":
                lo=inf[1]
                if w>1 and r.random()<.35:
                    up=inf[3][1:-1].split(":"); up=int(up[0])>int(up[1])
                    if r.random()<.4: return f"{tx}[{small(min(w,4),lo)}]",1
                    a=r.randrange(w); n=r.randrange(1,w-a+1)
                    if r.random()<.5: return (f"{tx}[{lo+a+n-1}:{lo+a}]" if up else f"{tx}[{lo+a}:{lo+a+n-1}]"),n
                    if w>=8: return f"{tx}[{small(4,lo)} {'+' if r.random()<.7 or lo+3 else '-'}: 3]",3
                return tx,w
            if r.random()<stop: return tx,w
            if inf[0]=="s": q=r.randrange(len(inf[1])); tx+=f".f{q}"; t=inf[1][q]
            elif inf[0]=="u":
                if r.random()<.4: return tx+".raw",w
                tx+=".s.f0"; t=inf[1]
            else: tx+=f"[{small(inf[2],inf[3])}]"; t=inf[1]
    out=[]; ports=[]; T=[ty(r.choice((1,2,2,3))) for _ in range(2)]
    vs=[]
    for u in range(3):
        t=r.choice(T); un=r.choice((None,None,2,3,4)); lo=r.choice((0,0,1,4)) if un else 0; dim=""
        if un: dim=f" [{lo}:{lo+un-1}]" if r.random()<.6 else f" [{lo+un-1}:{lo}]"
        vs.append((f"v{u}",t,un,lo)); out.append(f"  {t[0]} v{u}{dim};")
    def place(v):
        n,t,un,lo=v; return acc(n+(f"[{small(un,lo)}]" if un else ""),t)
    def ex(d=0,rd=vs):
        x=r.random()
        if d>2 or x<.3: return r.choice(("a","b","s","w","sa","sb","12'h5a5","-3","4'sd5","{a,b}","w[k*4 +: 6]","sa[7:3]"))
        if x<.55 and rd: return place(r.choice(rd))[0]
        if x<.72: return f"({ex(d+1,rd)} {r.choice(('+','-','*','^','&','|'))} {ex(d+1,rd)})"
        if x<.77: return f"({ex(d+1,rd)} {r.choice(('<','==','>=','!=','<='))} {ex(d+1,rd)})"
        if x<.82: return f"({ex(d+1,rd)} {r.choice(('>>>','<<','>>'))} {r.choice(('k','i','3'))})"
        if x<.86: return f"$signed({{{ex(d+1,rd)}}})" if 0 else f"$signed({place(r.choice(rd))[0]})" if rd else "sa"
        if x<.89: return f"{r.choice((7,12,20))}'({ex(d+1,rd)})"
        if x<.92: return f"({ex(d+1,rd)} ? {ex(d+1,rd)} : {ex(d+1,rd)})"
        if x<.95: return f"{{{r.choice(('sa','a','w'))}, {r.choice(('s','b'))}, {{2{{k}}}}}}"
        if x<.97: return f"{r.choice(('~','-','^','&','|','!'))}({ex(d+1,rd)})"
        return r.choice(("$countones(w)","$clog2(a)","$onehot(b)","$onehot0(s)","$bits(v0)","(a inside {[8'd3:8'd90],8'hf0})"))
    def rhs(w,rd=vs):
        x=r.random()
        if x<.08: q=r.choice((1,2,3,4,8)); m,z=r.choice((('w',40),('a',8),('{a,b,s}',20))); return f"({z}'({{<<{q}{{{m}}}}}) >> {r.randrange(4)})"
        return ex(0,rd)
    for u,v in enumerate(vs):
        n,t,un,lo=v; rd=vs if r.random()<.5 else vs[:u]; how=r.choice(("ff","ff","ff2","comb","ffb","rst","fun"))
        whole=lambda val: (f"{n} = '{{default: {val}}};" if un else f"{n} = {val};")   # noqa
        def wr(op,rd):
            p,w=place(v)
            if op=="=" and r.random()<.12: p2,w2=place(v); return f"{{{p}, {n if 0 else 'tmp%d'%u}}} = {rhs(w,rd)};"
            return f"{p} {op if op=='<=' or r.random()<.8 else r.choice(('+=','^=','|='))} {rhs(w,rd)};"
        def body(op,rd,k):
            o=[]
            for _ in range(k):
                x=r.random()
                if x<.55: o.append(wr(op,rd))
                elif x<.8: o.append(f"if ({ex(1,rd)}) begin {wr(op,rd)} end else begin {wr(op,rd)} end")
                elif x<.9: o.append(f"case ({r.choice(('i','s','k'))}) 1: {wr(op,rd)} 2,3: {wr(op,rd)} default: {wr(op,rd)} endcase")
                else: o.append(f"for (int q=0;q<3;q++) if (a[q]) begin {wr(op,rd)} end")
            return " ".join(o)
        out.append(f"  logic [2:0] tmp{u};")
        if how=="ff": out.append(f"  always_ff @(posedge clk) begin {body('<=',vs,r.choice((1,2,3)))} end")
        elif how=="ff2":
            out.append(f"  always_ff @(posedge clk) if (s[3]) begin {body('<=',vs,2)} end else begin {body('<=',vs,1)} end")
        elif how=="ffb": out.append(f"  always @(posedge clk) begin {t[0]} t; t = {place(v)[0]}; {body('<=',vs,1)} {place(v)[0]} <= t; end")
        elif how=="rst":
            z=f"{n} <= '{{default: '0}};" if un else f"{n} <= {r.choice(('0','1','-5'))};"
            out.append(f"  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {z} end else begin {body('<=',vs,2)} end")
        elif how=="comb":
            out.append(f"  always_comb begin tmp{u} = 0; {whole(r.choice(('0','1','-1')))} {body('=',rd[:u],r.choice((1,2,3)))} end")
        else:
            out.append(f"  function automatic {t[0]} f{u}(input {t[0]} x, input signed [7:0] m); {t[0]} y; y = x; {acc('y',t,.1)[0]} = {r.choice(('m','a','m*x','x>>k'))}; if (s[1]) return {t[0] if 'logic' not in t[0] else ''}{chr(39)+'(' if 'logic' not in t[0] else '('}y ^ m); return y; endfunction")
            q=f"{n}[{small(un,lo)}]" if un else n
            out.append(f"  always_ff @(posedge clk) {q} <= f{u}({n+'['+small(un,lo)+']' if un else n}, sb);")
        for q in range(un or 1): ports.append(f"output [{t[1]-1}:0] o{u}_{q}"); out.append(f"  assign o{u}_{q} = {n}{f'[{lo+q}]' if un else ''};")
    ports.append("output [39:0] e0, e1"); out.append(f"  assign e0 = {ex()}; assign e1 = {ex()};")
    return f"module {name}(input clk, rst_n, input [7:0] a, b, input signed [7:0] sa, input signed [4:0] sb, input [3:0] s, input [1:0] i, j, input [2:0] k, input [39:0] w, {', '.join(ports)});\n"+"\n".join(typ+out)+"\nendmodule\n","clk=2 rst_n"
