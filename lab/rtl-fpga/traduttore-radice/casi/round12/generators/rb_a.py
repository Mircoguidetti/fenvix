"""reader B, sixth pass: idioms of real code, wired to each other at random"""
def make(name, r):
    pool=[("a",8,0),("b",8,0),("c",4,0),("d",16,0),("e",1,0),("s",8,1),("w",72,0)]; decl=[]; body=[]; n=[0]; regs=[]
    def new(p="x"): n[0]+=1; return f"{p}{n[0]}"
    def pick(w=None):
        k=[x for x in pool if w is None or x[1]==w]; return r.choice(k or pool)
    def fit(x,w):
        nm,wx,s=x
        if wx==w: return nm
        if wx>w: lo=r.randrange(wx-w+1); return f"{nm}[{lo}+:{w}]" if w>1 else f"{nm}[{lo}]"
        return r.choice([f"{w}'({nm})", f"{{{{{w-wx}{{1'b{r.randrange(2)}}}}},{nm}}}"])
    def ex(w,d=2,sig=None):
        """expression of w bits"""
        k=r.random(); g=lambda ww=w: ex(ww,d-1,sig)
        if d==0 or k<.18: return fit(sig if sig and r.random()<.4 else pick(),w)
        if k<.5: return f"({g()} {r.choice(['+','-','^','&','|','^','*'])} {g()})"
        if k<.58: return f"({ex(1,d-1,sig)} ? {g()} : {g()})"
        if k<.64: return f"({g()} {r.choice(['>>','<<','>>>'])} {fit(pick(),r.choice([2,3]))})"
        if k<.7: return f"{w}'($signed({fit(pick(),r.choice([3,5,7]))}) {r.choice(['+','*','>>>','-'])} $signed({fit(pick(),r.choice([3,4,6]))}))"
        if k<.75 and w>1: c=r.randrange(1,w); return f"{{{ex(c,d-1,sig)},{ex(w-c,d-1,sig)}}}"
        if k<.8 and w==1: x=r.choice([3,8,12]); return f"({ex(x,d-1,sig)} {r.choice(['==','<','>=','!='])} {ex(x,d-1,sig) if r.random()<.5 else str(x)+chr(39)+'d'+str(r.randrange(1<<x))})"
        if k<.85 and w==1: return f"({r.choice(['&','|','^','~&','~|','!'])}{ex(r.choice([2,4,9]),d-1,sig)})"
        if k<.88: return f"(~{g()})"
        if k<.92 and w>=2: x=pick(); return f"{w}'({x[0]}[{fit(pick(),2 if x[1]<16 else 3) if x[1]>1 else 0}])" if x[1]>1 else g()
        if k<.95 and w>=4: return f"{w}'({r.choice(['$countones','$clog2','$onehot','$onehot0'])}({ex(6,d-1,sig)}))"
        return f"{w}'d{r.randrange(1<<min(w,16))}"
    def add(nm,w,s=0): pool.append((nm,w,s))
    def ff(rst=None):
        ed="posedge clk" if r.random()<.85 else "negedge clk"; k=r.random()
        return (f"always_ff @({ed} or negedge rn) if (!rn) ", 1) if k<.3 else (f"always_ff @({ed}) if (!rn) ",1) if k<.45 else (f"always @({ed}) ",0)
    def fifo():
        m,wp,rp,q=new("m"),new("wp"),new("rp"),new("q"); lg=r.choice([1,2,3]); w=r.choice([5,8,16,33]); h,rs=ff()
        decl.append(f"logic [{w-1}:0] {m} [{1<<lg}]; logic [{lg}:0] {wp}, {rp}; wire {q}f = ({wp}=={{~{rp}[{lg}],{rp}[{lg-1}:0]}}), {q}e = {wp}=={rp}; wire [{w-1}:0] {q}={m}[{rp}[{lg-1}:0]];")
        p,o=ex(1),ex(1); body.append(f"{h}{'begin '+wp+'<=0; '+rp+'<=0; end else ' if rs else ''}begin if ({p} && !{q}f) begin {wp}<={wp}+1'b1; {r.choice([m+'['+wp+'['+str(lg-1)+':0]] <= '+ex(w)+';'])} end if ({o} && !{q}e) {rp}<={rp}+1'b1; end")
        add(q,w); add(q+"f",1); add(q+"e",1)
    def fsm():
        t,s,o=new("t"),new("st"),new("o"); names=[f"{t.upper()}{i}" for i in range(r.choice([3,4,5]))]; codes=r.sample(range(8),len(names))
        decl.append(f"typedef enum logic [2:0] {{{', '.join(f'{a}=3{chr(39)}d{b}' for a,b in zip(names,codes))}}} {t}; {t} {s}, {s}n; logic [5:0] {o};")
        k=r.choice(["unique case","case","priority case","case"]); arms=" ".join(f"{a}: "+r.choice([f"if ({ex(1)}) {s}n = {r.choice(names)};", f"begin {s}n = {ex(1)} ? {r.choice(names)} : {r.choice(names)}; {o} = {ex(6)}; end", f"{{{o}[5:2],{o}[1:0]}} = {ex(6)};", f"begin if ({ex(1)}) {s}n={r.choice(names)}; else if ({ex(1)}) begin {s}n={s}.next(); end {o}[{r.randrange(6)}] = {ex(1)}; end"]) for a in names)
        body.append(f"always_comb begin {s}n = {s}; {o} = {ex(6)}; {k} ({s}) {arms} default: {s}n = {names[0]}; endcase end"); body.append(f"always_ff @(posedge clk or negedge rn) if (!rn) {s} <= {names[0]}; else {s} <= {s}n;"); add(o,6); add(s,3)
    def rf():
        m,q=new("rf"),new("q"); by=r.choice([1,2,4]); w=8*by; lg=r.choice([2,3]); style=r.randrange(4)
        decl.append(f"logic {'['+str(by-1)+':0][7:0]' if by>1 and style else '['+str(w-1)+':0]'} {m} [{1<<lg}]; logic [{w-1}:0] {q};"); sty=by>1 and style; ad=ex(lg)
        lhs=(lambda i:f"{m}[{ad}][{i}]") if sty else (lambda i:f"{m}[{ad}][8*{i}+:8]"); op=r.choice(["<=","<=","="])
        if style==1: body.append(f"for (genvar i=0;i<{by};i++) always @(posedge clk) if ({ex(by)+'[i]' if 0 else fit(('d',16,0),by)+'' if by==1 else 'd['+str(r.randrange(8))+'+i]'}) {lhs('i')} <= {ex(8)};")
        else: body.append(f"always @(posedge clk) begin for (int i=0;i<{by};i++) if (d[i+{r.randrange(8)}]) {lhs('i')} {op} {ex(8)}; {q} <= {m}[{ex(lg)}]; end")
        if style==1: body.append(f"assign {q} = {m}[{ex(lg)}];")
        add(q,w)
    def slices():
        """new code: many processes on the same vector, at positions that change inside of their own part"""
        g=new("g"); parts=r.choice([2,4]); lg=r.choice([1,2,3]); w=parts<<lg; op=r.choice(["=","<=","="]); ty=r.randrange(3)
        if ty==0:
            decl.append(f"logic [{w-1}:0] {g};"); cons=r.choice(["f","g","h"])
            for p in range(parts): 
                ix=ex(lg); ix=ix if ix[0]!="(" else f"{lg}'{ix}"; pos=f"{{{(parts-1).bit_length()}'d{p},{ix}}}" if cons=="f" else f"{(p<<lg)}+{lg}'({ix})" if cons=="g" else f"{(p<<lg)+(1<<lg)-1}-{lg}'({ix})"
                h,rs=ff(); rst=f"{g}[{p<<lg}+:{1<<lg}] {op} {r.randrange(1<<(1<<lg))}; else " if rs else ""
                own=r.random()<.3; body.append(f"{h}{rst}if ({ex(1)}) {g}[{pos}] {op} {ex(1)}{f' ^ {g}[{p<<lg}]' if own else ''};")
        elif ty==1:
            decl.append(f"logic [{parts-1}:0][{(1<<lg)-1}:0] {g};"); rg=r.random()<.4; body.append(f"for (genvar i=0;i<{parts};i++) always @(posedge clk) if (d[i]) {g}[i]{'['+fit(('a',8,0),lg)+']' if rg else ''} {op} {ex(1 if rg else 1<<lg)};")
        else:
            decl.append(f"logic [{w-1}:0] {g};"); cuts=sorted(r.sample(range(1,w),min(parts,w)-1)) if w>parts else [1]; cuts=[0,*cuts,w]
            for a,b in zip(cuts,cuts[1:]): h,rs=ff(); body.append(f"{h}{f'{g}[{b-1}:{a}] {op} 0; else ' if rs else ''}begin if ({ex(1)}) {g}[{b-1}:{a}] {op} {ex(b-a)}; {f'if ({ex(1)}) {g}[{a}] {op} {ex(1)};' if r.random()<.4 else ''} end")
        add(g,w)
    def table():
        """rows and columns"""
        m,q=new("tb"),new("q"); R,C=r.choice([(2,4),(3,4),(4,2),(2,3)]); w=r.choice([4,8]); decl.append(f"logic [{w-1}:0] {m} [{R}][{C}];")
        lc=(C-1).bit_length(); lr=(R-1).bit_length()
        for i in range(R):
            if r.random()<.2: continue
            body.append(f"always @({r.choice(['posedge','posedge','negedge'])} clk) if ({ex(1)}) {m}[{i}][{fit(pick(),lc)}] <= {ex(w)};")
        decl.append(f"logic [{w-1}:0] {q}; always_comb begin {q} = 0; for (int i=0;i<{R};i++) {q} {r.choice(['^=','+=','|='])} {m}[i][{fit(pick(),lc)}]; end"); add(q,w)
    def func():
        f,o=new("f"),new("o"); w=r.choice([4,8,12]); k=r.randrange(6); u=ex(w,2,("x",w,0))
        b=[f"if (x[{r.randrange(w)}]) return {ex(w,1,('x',w,0))}; {f} = {u};",
           f"{f} = 0; for (int i=0;i<{w};i++) if (x[i]) {f} = {w}'(i+1);",
           f"logic [{w-1}:0] t; t = x; for (int i=0;i<{w};i++) begin if (t[0]) break; t = t >> 1; end return t ^ {u};",
           f"{f} = {w}'d{r.randrange(w)}; for (int i={w-1};i>=0;i--) begin if (!x[i]) continue; {f} = {f} + {w}'(i); if ({f}[0]) return x; end",
           f"unique casez (x) {w}'b{''.join(r.choice('01??') for _ in range(w))}: {f} = {u}; {w}'b{''.join(r.choice('01???') for _ in range(w))}: {f} = ~x; default: {f} = '1; endcase",
           f"int j; j = 0; while (j < {w}) begin {f}[j] = x[{w-1}-j]; j++; end"][k]
        decl.append(f"function automatic logic [{w-1}:0] {f}(input logic [{w-1}:0] x); {b} endfunction")
        z=r.randrange(4)
        if z==0: decl.append(f"logic [{w-1}:0] {o}; assign {o} = {f}({ex(w)});")
        elif z==1: decl.append(f"logic [{w-1}:0] {o};"); body.append(f"always @(posedge clk) {o} <= {f}({ex(w)}) ^ {f}({ex(w)});")
        elif z==2: decl.append(f"logic [{w-1}:0] {o}, {o}m [3];"); body.append(f"always_ff @(posedge clk) {o}m <= '{{{f}({ex(w)}), {ex(w)}, {f}({o}m[0])}}; assign {o} = {o}m[{fit(pick(),2)}];")
        else: decl.append(f"logic [{w-1}:0] {o};"); body.append(f"always_comb begin {o} = {ex(w)}; if ({ex(1)}) {o} = {f}({o}); end")
        add(o,w)
    def struct():
        t,s=new("t"),new("sr"); fs=[(f"f{i}",r.choice([1,3,4,8])) for i in range(r.choice([2,3,4]))]; w=sum(x for _,x in fs)
        decl.append(f"typedef struct packed {{ {' '.join(f'logic [{x-1}:0] {a};' for a,x in fs)} }} {t}; {t} {s}, {s}n;")
        st=" ".join(r.choice([f"{s}n.{a} = {ex(x)};",f"if ({ex(1)}) {s}n.{a} = {ex(x)};",f"if ({ex(1)}) {s}n = '{{default:'0}};" ,f"{s}n.{a}[{r.randrange(x)}] = {ex(1)};"]) for a,x in r.choices(fs,k=3))
        body.append(f"always_comb begin {s}n = {s}; {st} end"); h,rs=ff(); body.append(f"{h}{f'{s} <= {chr(39)}{{default:{chr(39)}1}}; else ' if rs else ''}{s} <= {s}n;"); add(s,w); add(f"{s}n",w)
    def blocking():
        x,y=new("bx"),new("by"); w=r.choice([4,8]); decl.append(f"logic [{w-1}:0] {x},{y}; logic [{w-1}:0] {x}t;")
        body.append(f"always @(posedge clk) begin {x}t = {ex(w)}; if ({ex(1)}) {x}t = {x}t + {x}; {r.choice([f'{x}t[{r.randrange(w)}] = {ex(1)};','',f'{x}t[{fit(pick(),2)}] = ~{x}t[0];'])} {x} <= {x}t; {{{y}[0],{y}[{w-1}:1]}} <= {x}t ^ {ex(w)}; end"); add(x,w); add(y,w)
    def latch():
        q=new("lq"); w=r.choice([1,4,8]); decl.append(f"logic [{w-1}:0] {q};"); c=r.choice(["!clk","clk",ex(1)]); body.append(f"always_latch if ({c}) {q} = {ex(w)};"); add(q,w)
    def lhs():
        x,y=new("p"),new("p"); a,b=r.choice([3,5,8]),r.choice([1,4,7]); decl.append(f"logic [{a-1}:0] {x}; logic [0:{b-1}] {y};"); ed=r.random()<.6
        body.append(f"{'always @(posedge clk)' if ed else 'always_comb'} {{{x},{y}}} {'<=' if ed else '='} {ex(a+b) if r.random()<.6 else '{<<{'+ex(a+b)+'}}'};"); add(x,a)
    def div():
        k=new("dv"); decl.append(f"logic {k}; logic [7:0] {k}q;"); body.append(f"always @(posedge clk or negedge rn) if (!rn) {k} <= 0; else {k} <= ~{k}{'' if r.random()<.5 else ' ^ '+fit(pick(),1)}; always @(posedge {k} {'or negedge rn' if 1 else ''}) if (!rn) {k}q <= 0; else {k}q <= {k}q + {ex(8)};"); add(k+"q",8)
    kinds=[fifo,fsm,rf,rf,slices,slices,slices,table,table,func,func,struct,blocking,latch,lhs,div]
    for _ in range(r.choice([2,3,4,5])): r.choice(kinds)()
    outs=[x for x in pool if x[0] not in "abcdesw"]; o=[f"assign out{i} = {x[0]};" for i,x in enumerate(outs)]
    ports=", ".join(f"output [{x[1]-1}:0] out{i}" for i,x in enumerate(outs))
    return f"//C clk=2@0 rn\nmodule {name}(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, {ports});\n"+"\n".join(decl)+"\n"+"\n".join(body)+"\n"+"\n".join(o)+"\nendmodule\n"
