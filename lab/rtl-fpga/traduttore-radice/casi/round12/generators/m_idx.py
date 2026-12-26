"""writes and reads behind guards on the index: the guard says one thing and the index is made from it by sums, multiplications, pieces, signs, functions, case; some guards are right, some are one off; loops, two dimensions, structs, fields"""
def make(name,r):
    P=lambda *x:r.choice(x); L=[]; O=[]; iw=P(3,4,5,6,8,16,32); sg=r.random()<.35; T="signed " if sg else ""; seq=r.random()<.6; o="<=" if seq else "="; tk="posedge clk"
    def lit(k): return P(str(k),str(k),f"{max(iw,k.bit_length()+1)}'d{k}" if k>=0 else str(k))
    for q in range(P(1,2,3)):
        N=P(4,6,8,10,12,16,20,33,40,70); ew=P(1,1,2,4,8); shape=P("bit","part","elem","arr","field"); n=N
        off=P(0,0,1,2,3); f=P("x","x + K","x - K","x * M","{x, 1'b0}","x >> 1","x[2:0]","x[2:0] + K","(x % NN)","(c ? x : 0)","y0 + x[1:0]","int'(x)","x + y0[0]")
        K=off; M=P(2,3); hi=N-1
        lim={"x":hi,"x + K":hi-K,"x - K":hi+K,"x * M":hi//M,"{x, 1'b0}":hi//2,"x >> 1":2*hi+1,"x[2:0]":hi,"x[2:0] + K":hi-K,"(x % NN)":1000,"(c ? x : 0)":hi,"y0 + x[1:0]":hi-3,"int'(x)":hi,"x + y0[0]":hi-1}[f]
        top=(1<<iw-(1 if sg else 0))-1; lim=max(0,min(lim+P(0,0,0,0,1,-1),top)); lo=K if f=="x - K" else 0; lo=max(0,lo+P(0,0,0,-1)); lo=min(lo,top)
        v="y0" if f=="y0 + x[1:0]" else "x"
        e=f.replace("NN",str(N)).replace("K",str(K)).replace("M",str(M))
        if "x[" in e and iw<3: e="x"
        up=[f"{v} <= {lit(lim)}",f"{v} < {lit(lim+1)}" if lim<top else f"{v} <= {lit(lim)}",f"!({v} > {lit(lim)})",f"{lit(lim)} >= {v}",f"{v} inside {{[{lo}:{lim}]}}"]
        dn=[f"{v} >= {lit(lo)}",f"!({v} < {lit(lo)})",f"{v} > {lit(lo-1)}" if lo else f"{v} >= 0"]
        g=P(*up); 
        if sg or lo: g=P(f"{g} && {P(*dn)}",f"{P(*dn)} && {g}",f"({g}) & ({P(*dn)})")
        extra=P("","","c","y0[1]","!c"); g=f"{extra} && {g}" if extra else g
        if r.random()<.12: g=f"({g}) || ({v} == {lit(min(top,P(0,1,hi)))})"
        if r.random()<.1: g=f"{v} == {lit(min(top,P(hi,hi+1,0)))} || {v} == {lit(min(top,P(1,2,hi)))}"
        m=f"m{q}"; val=f"d ^ {q}"
        if shape=="bit": L.append(f"logic [{N-1}:0] {m};"); lhs=f"{m}[{e}]"; clr="'0"; w=1; W=N
        elif shape=="part": w=P(2,3); L.append(f"logic [{N+w-2}:0] {m};"); lhs=f"{m}[({e}) +: {w}]"; clr="'0"; W=N+w-1
        elif shape=="elem": L.append(f"logic [{N-1}:0][{ew-1}:0] {m};"); lhs=f"{m}[{e}]"; clr="'0"; w=ew; W=N*ew
        elif shape=="arr": L.append(f"logic [{ew-1}:0] {m} [{N}];"); lhs=f"{m}[{e}]"; clr="'{default: '0}"; w=ew; W=ew
        else: L.append(f"struct packed {{logic [2:0] h; logic [{N-1}:0] b; logic t;}} {m};"); lhs=f"{m}.b[{e}]"; clr="'0"; w=1; W=N+4
        style=P("if","if","tern","loop","fn","early","case")
        if style=="tern" : body=f"{m}[{f'({g}) ? {e} : 0'}{f' +: {w}' if shape=='part' else ''}] {o} {val};" if shape!="field" else f"{m}.b[({g}) ? {e} : 0] {o} {val};"
        elif style=="loop": body=f"for (int k = 0; k < {P(2,3)}; k++) if ({g}) {lhs} {o} {val} + k;"
        elif style=="early": body=f"begin : bl{q} if (!({g})) disable bl{q}; {lhs} {o} {val}; end" if 0 else f"if (!({g})) ; else {lhs} {o} {val};"
        elif style=="case": body=f"case (1'b1) {g}: {lhs} {o} {val}; default: ; endcase"
        elif style=="fn": L.append(f"function automatic logic ok{q}(input {T}[{iw-1}:0] x, y0, input c); return {g}; endfunction"); body=f"if (ok{q}(x, y0, c)) {lhs} {o} {val};"
        else: body=f"if ({g}) {lhs} {o} {val};"
        if seq: L.append(f"always_ff @({tk}{P('',' or negedge rn')}) "+(f"if (!rn) {m} <= {clr}; else ")+body)
        else: L.append(f"always_comb begin {m} = {clr}; {body} end")
        # and a read behind the same guard, or another
        rl=lhs if r.random()<.6 or shape=="field" else lhs; O.append(f"o{q}"); L.append(f"wire [7:0] o{q} = ({g}) ? 8'({rl}) : 8'd{r.randrange(200)};")
        O.append(f"p{q}"); L.append(f"logic [7:0] p{q}; always_comb begin p{q} = 0; "+(f"for (int k = 0; k < {N}; k++) p{q} = {{p{q}[6:0], p{q}[7] ^ (^{m}{'.b' if shape=='field' else ''}[k])}};")+" end")
    return f"//C clk=2 rn\nmodule {name}(input clk, rn, c, input {T}[{iw-1}:0] x, y0, input [7:0] d, output [{8*len(O)-1}:0] z);\n"+"\n".join(L)+f"\nassign z = {{{', '.join(O)}}};\nendmodule\n"
