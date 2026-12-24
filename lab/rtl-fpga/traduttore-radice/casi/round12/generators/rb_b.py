"""reader B, sixth pass: clock and reset networks as in chips: dividers, gates, muxes, reset synchronizers, gray FIFOs, crossings"""
def make(name, r):
    nc=r.choice([1,1,2,2,3]); per=r.choice(["ck0=2@0,ck1=2@0,ck2=4@1","ck0=2@0,ck1=6@1,ck2=10@3","ck0=4@0,ck1=6@1,ck2=2@0","ck0=4@0,ck1=4@1,ck2=8@0"]).split(",")[:nc]
    clks=[f"ck{i}" for i in range(nc)]; rsts=["rn"]; sig=[("a",8),("b",8),("e",1),("c",4)]; D=[]; B=[]; n=[0]
    def new(p): n[0]+=1; return f"{p}{n[0]}"
    def fit(x,w):
        nm,wx=x
        if w==wx: return nm
        if w<wx: lo=r.randrange(wx-w+1); return f"{nm}[{lo}+:{w}]" if w>1 else f"{nm}[{lo}]"
        return f"{w}'({nm})"
    def ex(w,d=2):
        k=r.random()
        if d==0 or k<.3: return fit(r.choice(sig),w)
        if k<.75: return f"({ex(w,d-1)} {r.choice('+-^&|^')} {ex(w,d-1)})"
        if k<.85: return f"({ex(1,d-1)} ? {ex(w,d-1)} : {ex(w,d-1)})"
        if k<.95 and w==1: return f"({r.choice('&|^')}{ex(3,d-1)})"
        return f"~{fit(r.choice(sig),w)}"
    def ck(): return r.choice(clks)
    def edge(c): return ("posedge " if r.random()<.8 else "negedge ")+c
    def reg(w=None):
        q=new("q"); w=w or r.choice([1,4,8]); D.append(f"logic [{w-1}:0] {q};"); c=edge(ck()); k=r.random(); rs=r.choice(rsts); en=f"if ({ex(1)}) " if r.random()<.5 else ""; op="<=" if r.random()<.88 else "="
        nx=ex(w) if r.random()<.6 else f"{q} + {ex(w)}"
        if k<.55: B.append(f"always_ff @({c} or negedge {rs}) if (!{rs}) {q} {op} {r.randrange(1<<w)}; else {en}{q} {op} {nx};")
        elif k<.7: B.append(f"always_ff @({c}) if (!{rs}) {q} {op} {r.randrange(1<<w)}; else {en}{q} {op} {nx};")
        else: B.append(f"always @({c}) {en}{q} {op} {nx};")
        sig.append((q,w)); return q
    def div():
        q=new("dv"); c=edge(ck()); k=r.randrange(3); rs=r.choice(rsts)
        if k==0: D.append(f"logic {q};"); B.append(f"always_ff @({c} or negedge {rs}) if (!{rs}) {q} <= 0; else {q} <= ~{q};")
        elif k==1: D.append(f"logic [2:0] {q}c; wire {q} = {q}c[{r.randrange(3)}];"); B.append(f"always_ff @({c} or negedge {rs}) if (!{rs}) {q}c <= 0; else {q}c <= {q}c + 1;"); sig.append((q+"c",3))
        else: D.append(f"logic [1:0] {q}c; logic {q};"); B.append(f"always_ff @({c} or negedge {rs}) if (!{rs}) begin {q}c <= 0; {q} <= 0; end else if ({q}c == 2) begin {q}c <= 0; {q} <= ~{q}; end else {q}c <= {q}c + 1;")
        clks.append(q)
    def gate():
        g=new("cg"); c=ck(); k=r.randrange(4); en=ex(1)
        if k==0: D.append(f"logic {g}l; wire {g} = {c} & {g}l;"); B.append(f"always_latch if (!{c}) {g}l = {en};")
        elif k==1: D.append(f"logic {g}l; wire {g} = {c} & {g}l;"); B.append(f"always_ff @(negedge {c}) {g}l <= {en};")
        elif k==2: D.append(f"logic {g}l; wire {g} = {c} | ~{g}l;"); B.append(f"always_ff @(posedge {c}) {g}l <= {en};")
        else: D.append(f"logic {g}l; wire {g} = {c} & {g}l;"); B.append(f"always @* if (!{c}) {g}l <= {en};")
        clks.append(g)
    def mux():
        m=new("cm"); a,b=ck(),ck(); s=reg(1); D.append(f"wire {m} = {s} ? {a} : {b};"); clks.append(m)
    def rsync():
        q=new("rs"); c=ck(); rs=r.choice(rsts); D.append(f"logic {q}a, {q};"); B.append(f"always_ff @(posedge {c} or negedge {rs}) if (!{rs}) {{{q},{q}a}} <= 0; else {{{q},{q}a}} <= {{{q}a,1'b1}};"); rsts.append(q)
    def srst():
        q=new("sr"); f=reg(1); D.append(f"wire {q} = {r.choice(rsts)} & ~{f};"); rsts.append(q)
    def fifo():
        m=new("af"); w,x=ck(),ck(); rs=r.choice(rsts)
        D.append(f"logic [7:0] {m} [4]; logic [2:0] {m}w, {m}r, {m}wg, {m}rg, {m}w1, {m}w2, {m}r1, {m}r2; wire [2:0] {m}wn = {m}w + 3'({m}p), {m}rn = {m}r + 3'({m}o); wire {m}p, {m}o; wire [7:0] {m}q = {m}[{m}r[1:0]];")
        B.append(f"assign {m}p = {ex(1)} & ({m}wg != {{~{m}r2[2:1],{m}r2[0]}}), {m}o = {ex(1)} & ({m}rg != {m}w2);")
        B.append(f"always_ff @(posedge {w} or negedge {rs}) if (!{rs}) begin {m}w <= 0; {m}wg <= 0; {m}r1 <= 0; {m}r2 <= 0; end else begin {m}w <= {m}wn; {m}wg <= {m}wn ^ ({m}wn >> 1); {{{m}r2,{m}r1}} <= {{{m}r1,{m}rg}}; end")
        B.append(f"always_ff @(posedge {w}) if ({m}p) {m}[{m}w[1:0]] <= {ex(8)};")
        B.append(f"always_ff @(posedge {x} or negedge {rs}) if (!{rs}) begin {m}r <= 0; {m}rg <= 0; {m}w1 <= 0; {m}w2 <= 0; end else begin {m}r <= {m}rn; {m}rg <= {m}rn ^ ({m}rn >> 1); {{{m}w2,{m}w1}} <= {{{m}w1,{m}wg}}; end"); sig.append((m+"q",8))
    def lat():
        q=new("lt"); w=r.choice([1,8]); D.append(f"logic [{w-1}:0] {q};"); B.append(f"always_latch if ({r.choice(['','!'])}{r.choice([ck(),ck(),fit(r.choice(sig),1)])}) {q} = {ex(w)};"); sig.append((q,w))
    def dual():
        q=new("dd"); c=ck(); D.append(f"logic [7:0] {q}p, {q}n; wire [7:0] {q} = {c} ? {q}p : {q}n;"); B.append(f"always_ff @(posedge {c}) {q}p <= {ex(8)}; always_ff @(negedge {c}) {q}n <= {ex(8)};"); sig.append((q+"p",8)); (sig.append((q,8)) if r.random()<.3 else 0)
    def wire(): q=new("n"); w=r.choice([1,8]); D.append(f"logic [{w-1}:0] {q};"); B.append(r.choice([f"assign {q} = {ex(w)};",f"always_comb begin {q} = {ex(w)}; if ({ex(1)}) {q} = {ex(w)}; end"])); sig.append((q,w))
    reg()
    for _ in range(r.choice([3,4,5,6,7])): r.choice([reg,reg,reg,div,gate,gate,mux,rsync,srst,fifo,lat,dual,wire,wire])()
    reg()
    outs=[x for x in sig if x[0] not in "abec"]; r.shuffle(outs); outs=outs[:12]; p=", ".join(f"output [{w-1}:0] out{i}" for i,(_,w) in enumerate(outs))
    return f"//C {','.join(per)} rn\nmodule {name}(input {', '.join(clks[:nc])}, rn, input [7:0] a,b, input e, input [3:0] c, {p});\n"+"\n".join(D)+"\n"+"\n".join(B)+"\n"+"\n".join(f"assign out{i} = {x[0]};" for i,x in enumerate(outs))+"\nendmodule\n"
