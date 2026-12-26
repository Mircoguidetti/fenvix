"""the same function worked out before the circuit is there, for 16 numbers, and while it runs: x_ outputs have to be 0. Bodies as in real packages: tables of a CRC, gray codes, logarithms, encoders, small sorts, fields of structs, saturations"""
def make(name,r):
    P=lambda *x:r.choice(x); L=[]; O=[]
    for q in range(6):
        w=P(5,8,12,16,33,70); sg=P("","signed "); s2=P("","signed "); n=P(4,6,8); vs=["x","v","t"]
        def e(d=0):
            z=r.random()
            if z<.3 or d>2: return P(*vs)
            if z<.38: return P(f"{w}'d{r.randrange(1<<min(w,12))%(1<<w)}","-3","7","1","'1",f"{min(w,8)}'sd{r.randrange(1<<min(w,8)-1)}","8'hA5","4'd9")
            if z<.6: return f"({e(d+1)} {P('+','-','^','&','|','*')} {e(d+1)})"
            if z<.7: return f"({e(d+1)} {P('<<','>>','>>>','<<<')} {P('1','2','j','k[1:0]','3')})"
            if z<.76: return f"({c(d+1)} ? {e(d+1)} : {e(d+1)})"
            if z<.82: return f"{P('$signed','$unsigned')}({e(d+1)})"
            if z<.88: return f"{P(4,8,w,w+4)}'({e(d+1)})"
            if z<.93: return P("m[k[1:0]]","m[j & 3]",f"{{v[{w-2}:0], v[{w-1}]}}",f"{{x[0], t[{w-1}:1]}}","s.lo","s","8'(s.hi)")
            if z<.96: return f"({e(d+1)} {P('/','%')} {P('3','5','4')})"
            return P("$countones(v)","$clog2(v)","$bits(s)","k","j","-k")
        def c(d=0): return P(f"({e(d+1)} {P('<','>','==','!=','<=','>=')} {e(d+1)})",f"v[{r.randrange(w)}]","x[j & 3]","(^v)","k[0]",f"(j == {r.randrange(n)})","(v inside {[2:9], 20})","!t[0]")
        def st(d=0,lp=False):
            z=r.random()
            if z<.3: return f"{P('v','v','t')} {P('=','=','+=','^=','-=','>>=','<<=')} {P('1',e()) if r.random()<.2 else e()};".replace(">>= ",">>= 3'(").replace("<<= ","<<= 3'(") if False else f"{P('v','v','t')} {P('=','=','+=','^=','-=','|=')} {e()};"
            if z<.38: return f"v[{r.randrange(w)}] = {c()};"
            if z<.45: return f"v[(k & 3) +: 2] = {e()};"
            if z<.52: return f"m[{P('k[1:0]','j & 3','2')}] = {e()};"
            if z<.58: return P(f"s = {e()};",f"s.hi = {e()};",f"s.lo[1:0] = {e()};")
            if z<.63: return P("k++;","k += 3;","k = k ^ j;","--k;")
            if z<.75 and d<2: return f"if ({c()}) {st(d+1,lp)} else {st(d+1,lp)}"
            if z<.82 and d<2: return f"begin {st(d+1,lp)} {st(d+1,lp)} end"
            if z<.88 and d<2: return f"case ({P('k[1:0]','v[1:0]','x[2:1]')}) 0: {st(d+1,lp)} 1, 2: {st(d+1,lp)} default: {st(d+1,lp)} endcase"
            if z<.91: return f"if ({c()}) return {e()};"
            if z<.96 and lp: return f"if ({c()}) {P('break','continue')};"
            return "t = v;"
        body=" ".join(st() for _ in range(r.randint(0,2)))+f" for (j = {P(0,1)}; j < {n}; j{P('++',' += 2')}) begin {' '.join(st(0,True) for _ in range(r.randint(1,4)))} end "+" ".join(st() for _ in range(r.randint(0,2)))
        aw=P(4,4,8); arg=f"input logic {s2}[{aw-1}:0] x"
        L.append(f"function automatic logic {sg}[{w-1}:0] f{q}({arg}); logic {P('','signed ')}[{w-1}:0] v; logic [{w-1}:0] t; logic {P('','signed ')}[7:0] m [4]; ty s; int j; logic [3:0] k; v = x; t = ~v; k = 5; j = 0; s = 9'h0b3; for (int z = 0; z < 4; z++) m[z] = 8'(x) + 8'(z * 77); {body} return {P('v','v + t','t ^ v','v')}; endfunction")
        L.append(f"wire [{w-1}:0] c{q} [16], x{q}; for (genvar g = 0; g < 16; g++) begin : g{q} localparam logic [{w-1}:0] R = f{q}({aw}'(g * {P(1,17) if aw==8 else 1})); assign c{q}[g] = R; end".replace("(g * 17)","(g * 17)")); mul=17 if "g * 17" in L[-1] else 1
        L.append(f"assign x{q} = c{q}[a] ^ f{q}({aw}'({{4'd0, a}} * 8'd{mul}));"); O.append((f"x{q}",w))
    return "\n".join([f"typedef struct packed {{logic signed [3:0] hi; logic [4:0] lo;}} ty;\nmodule {name}(input [3:0] a, "+", ".join(f"output [{w-1}:0] o_{o}" for o,w in O)+");",*L,*(f"assign o_{o} = {o};" for o,w in O),"endmodule",""])
