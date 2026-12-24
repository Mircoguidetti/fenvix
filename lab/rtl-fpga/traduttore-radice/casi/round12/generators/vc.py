"""reader A, seventh pass: tables kept in one vector or in an array, written by several processes by row, by column or by diagonal, at constant and at changing positions, with = and <=, on several edges, in logic and in latches"""
def make(name, r):
    D=[]; B=[]; outs=[]; bits=["s","a[0]","b[5]"]; vec=["a","b"]
    clk=lambda: r.choice(["posedge clk"]*5+["posedge ck2","negedge clk"])
    def val(w,own=None):
        x=r.choice(vec); k=r.random()
        return f"{w}'({x} {r.choice('+^&|')} {r.choice(vec)})" if k<.5 else f"{w}'({x} >> {r.randrange(4)})" if k<.8 else f"{w}'({r.randrange(256)})"
    for t in range(r.randrange(1,4)):
        m=f"m{t}"; rows=r.choice([2,3,4,4,8]); cw=r.choice([1,2,4,8]); cols=r.choice([2,2,4,3]); W=rows*cw*cols; kind=r.choice(["flat","flat","pack","pack2","arr"]); rb=max(1,(rows-1).bit_length()); cb=max(1,(cols-1).bit_length())
        D.append({"flat":f"logic [{W-1}:0] {m};","pack":f"logic [{rows-1}:0][{cols*cw-1}:0] {m};","pack2":f"logic [{rows-1}:0][{cols-1}:0][{cw-1}:0] {m};","arr":f"logic [{cols*cw-1}:0] {m} [{rows}];"}[kind])
        def at(row,col,w=None):
            w=w or cw; c=f"{col}*{cw}"
            return {"flat":f"{m}[({row})*{cols*cw}+{c} +: {w}]","pack":f"{m}[{row}][{c} +: {w}]","pack2":f"{m}[{row}][{col}]" if w==cw else f"{m}[{row}][{col}][{w-1}:0]","arr":f"{m}[{row}][{c} +: {w}]"}[kind]
        ri=lambda: r.choice([f"a[{r.randrange(9-rb)}+:{rb}]",f"b[{r.randrange(9-rb)}+:{rb}]"]) if rows in (2,4,8) else r.choice([f"(a[1:0]==3?2'd0:a[1:0])",f"b[{rb-1}:0]"]) if r.random()<.8 else str(r.randrange(rows))
        style=r.choice(["ff","ff","ff","comb","latch"]); by=r.choice(["col","row","row","mixed"]); op=r.choice(["<=","<=","="]) if style=="ff" else "="; ck=clk(); rst=r.random()<.4; same=r.random()<.8
        if by=="col": parts=[(None,c) for c in range(cols)]
        elif by=="row": parts=[(x,None) for x in range(rows)]
        else: parts=[(x,c) for x in range(rows) for c in range(cols)]
        ci=lambda: f"b[{r.randrange(9-cb)}+:{cb}]" if cols in (2,4) else "(b[1:0]==3?2'd1:b[1:0])"
        gen=r.random()<.4
        def body(x,c,g=None):
            X=lambda: g if g and by=="row" else str(x) if x is not None else ri(); C=lambda: g if g and by=="col" else str(c) if c is not None else ci(); o=op
            cl="" ; e=r.choice(bits); 
            if style=="comb":
                allp=" ".join(f"for (int i=0;i<{rows};i++) {at('i',C())} = {cw}'(i);" for _ in [0]) if by=="col" else f"for (int i=0;i<{cols};i++) {at(X(),'i')} = {cw}'(b);" if by=="row" else f"{at(X(),C())} = {val(cw)};"
                return f"{allp} if ({e}) {at(X(),C())} = {val(cw)};"
            if style=="latch": return f"if ({e}) {at(X(),C())} = {val(cw)};"
            w=f"if ({e}) {at(X(),C())} {o} {val(cw)};" if r.random()<.7 else f"{at(X(),C())} {o} {val(cw)};"
            if r.random()<.3: w+=f" if ({r.choice(bits)}) {at(X(),C(),max(1,cw//2))} {o} {val(max(1,cw//2))};"
            if r.random()<.25: w+=f" if ({at(X(),C())} == {cw}'(a)) {at(X(),C())} {o} {at(X(),C())} + {cw}'(1);"
            if rst: z=f"for (int i=0;i<{rows};i++) {at('i',C())} {o} '0;" if by=="col" else f"for (int i=0;i<{cols};i++) {at(X(),'i')} {o} '0;" if by=="row" else f"{at(X(),C())} {o} '0;"; w=f"if (!rn) begin {z} end else begin {w} end"
            return w
        head=lambda k: {"ff":f"always_ff @({k}{' or negedge rn' if rst and arst else ''})","comb":"always_comb","latch":"always_latch"}[style]
        arst=r.random()<.5
        if gen and by in ("row","col"): B.append(f"for (genvar g=0; g<{rows if by=='row' else cols}; g++) {head(ck)} begin {body(0 if by=='row' else None, 0 if by=='col' else None,'g')} end")
        else:
            for x,c in parts:
                if r.random()<.9 or style=="comb": B.append(f"{head(ck if same else clk())} begin {body(x,c)} end")
        q=f"q{t}"; D.append(f"logic [7:0] {q};"); rd=at(ri(),ci())
        B.append(f"always_ff @({clk()}) {q} <= {q} + 8'({rd});" if r.random()<.6 else f"assign {q} = 8'({rd});"); vec.append(q)
        fl=m if kind!="arr" else "{"+",".join(f"{m}[{i}]" for i in range(rows))+"}"; outs+= [(q,8),(fl,W)]
    p=", ".join(f"output [{w-1}:0] o{i}" for i,(_,w) in enumerate(outs))
    return f"//C clk=2@0,ck2={r.choice(['2@0','6@1','4@1'])} rn\nmodule {name}(input clk, ck2, rn, s, input [7:0] a, b, {p});\n"+"\n".join(D+B)+"\n"+"\n".join(f"assign o{i} = {x};" for i,(x,_) in enumerate(outs))+"\nendmodule\n"
