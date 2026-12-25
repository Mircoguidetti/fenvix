import random,os,sys
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import c_gt as gt
B=[f for f in gt.B if f.__name__ not in("asrt",)]*1
def T(f): B.append(f); B.append(f); return f
@T
def cols(r,i,a,b,c,ck):
    k=r.choice([2,4]); n=8//k
    kind=r.choice(["ff","comb","latch"])
    x=f"logic [31:0] v{i}; for (genvar g=0; g<{n}; g++) begin : gc{i} "
    if kind=="ff": x+=f"always_ff @({ck}) if ({a}[g]) v{i}[8*{b}[1:0] + g*{k} +: {k}] <= {c}[g*{k} +: {k}]; end"
    elif kind=="comb": x+=f"always_comb begin for (int r=0;r<4;r++) v{i}[r*8+g*{k} +: {k}] = {k}'({a}[7:4] + r); v{i}[{{{b}[1:0], 3'(g*{k})}} +: {k}] = {c}[g*{k} +: {k}]; end end"
    else: x+=f"always_latch if (!clk) v{i}[{{{b}[1:0], 3'(g*{k})}} +: {k}] = {c}[g*{k} +: {k}]; end"
    return x, f"v{i}[8*{a}[1:0] +: 8]"
@T
def lata(r,i,a,b,c,ck):
    return f"logic [7:0] rf{i}[4]; logic [3:0] en{i}; logic [7:0] d{i}; always_ff @(posedge clk) d{i} <= {c}; for (genvar g=0;g<4;g++) begin : gl{i} logic l; always_latch if (!clk) l = {a}[7:6] == g; assign en{i}[g] = clk & l; always_latch if (en{i}[g]) rf{i}[g] = d{i}; end", f"(rf{i}[{b}[1:0]] ^ 8'(en{i}))" if r.random()<.0 else f"rf{i}[{b}[1:0]]"
@T
def diveq(r,i,a,b,c,ck):
    return f"logic k{i} = 0, j{i} = 0; always @({ck}) k{i} = {r.choice(['~k%d'%i, a+'[1]'])}; always @(posedge k{i}) j{i} {r.choice(['=','<='])} ~j{i}; logic [7:0] q{i}, p{i}; always_ff @({r.choice(['posedge','negedge'])} j{i}) q{i} <= {b}; always_ff @(posedge k{i}) p{i} <= p{i} + q{i};", f"(p{i} ^ q{i})"
@T
def ncrst(r,i,a,b,c,ck):
    return f"logic s{i}, u{i}; always_ff @(posedge clk or posedge rst) if (rst) {{s{i},u{i}}} <= 2'b11; else {{s{i},u{i}}} <= {{u{i},1'b0}}; logic [7:0] q{i}; always_ff @({r.choice(['posedge clk','negedge clk','posedge clk2'])} or posedge s{i}) if (s{i}) q{i} <= {r.choice(['8d5'.replace('8d5',chr(56)+chr(39)+'d5'),a])}; else q{i} <= q{i} ^ {b};", f"q{i}"
@T
def afifo(r,i,a,b,c,ck):
    return f"logic [7:0] m{i}[4]; logic [2:0] w{i}, r{i}, ws{i}, rs{i}; logic [7:0] o{i}; always_ff @(posedge clk) begin rs{i} <= r{i}; if ({a}[0] && (w{i} - rs{i}) != 4) begin m{i}[w{i}[1:0]] <= {b}; w{i} <= w{i} + 1; end end always_ff @(posedge clk2) begin ws{i} <= w{i}; if ({c}[0] && r{i} != ws{i}) begin o{i} <= m{i}[r{i}[1:0]]; r{i} <= r{i} + 1; end end", f"(o{i} + 8'(w{i} - r{i}))"
@T
def c2(r,i,a,b,c,ck):
    return f"logic [7:0] x{i}, y{i}; always_ff @(posedge clk) x{i} <= {a} ^ y{i}; always_ff @({r.choice(['posedge','negedge'])} clk2) y{i} {r.choice(['<=','<=','='])} x{i} + {b};", f"(x{i} ^ y{i})"
@T
def lvreg(r,i,a,b,c,ck):
    return f"logic [7:0] q{i}, z{i}; always_ff @({ck}) q{i} <= {a}; always @(q{i} or {b}[0]) z{i} = q{i} + {r.choice([c, 'z%d'%i, b])};", f"z{i}"
@T
def loopw(r,i,a,b,c,ck):
    return f"logic [7:0] s{i}[4]; int n{i}; always_ff @({ck}) begin for (int k=3;k>0;k--) s{i}[k] <= s{i}[k-1]; s{i}[0] <= {a}; end always_comb begin n{i} = 0; do begin if (s{i}[n{i}][0]) break; n{i}++; end while (n{i} < 3); end", f"(s{i}[n{i}[1:0]] ^ 8'(n{i}))"
@T
def sva(r,i,a,b,c,ck):
    s=r.choice([f"{a}[0] |-> ##[1:2] {b}[0]", f"{a}[1] ##1 {b}[1] |=> {c}[0]", f"$rose({a}[0]) |-> {b}[2]", f"{a}[0] |=> $stable({b}[3])", f"{a}[2] |-> ({b}[0] or ##1 {c}[1])"])
    return f"logic [7:0] f{i} = 0; as{i}: assert property (@(posedge clk) {s}) else f{i} <= f{i} + 8'd{r.randrange(1,99)};", f"f{i}"
@T
def arrs(r,i,a,b,c,ck):
    return f"typedef struct packed {{logic [3:0] t; logic [3:0] d;}} p{i}_t; p{i}_t x{i}[3], y{i}[3]; always_comb begin y{i} = x{i}; if ({a}[0]) y{i}[{b}[0]].d = {c}[3:0]; else y{i}[2] = {a}; if ({a}[1]) for (int k=0;k<3;k++) y{i}[k].t ^= y{i}[2-k].d; end always_ff @({ck}) if ({c}[7]) x{i} <= y{i}; else x{i}[{b}[2]].t <= {a}[7:4];", f"(y{i}[{r.randrange(3)}] ^ x{i}[{r.randrange(3)}])"
@T
def refin(r,i,a,b,c,ck):
    return f"function automatic void sw{i}(ref logic [7:0] x, ref logic [7:0] y); logic [7:0] t; t = x; x = y; y = t ^ 8'(x[0]); endfunction logic [7:0] g{i}, h{i}; always @({ck}) begin if ({a}[0]) sw{i}(g{i}, h{i}); else g{i} = {b}; h{i} = h{i} + {c}; end", f"(g{i} ^ h{i})"
def make(name,r):
    n=r.randint(3,5); sig=["a","b","c","a","b"]; body=[]; clks=["posedge clk"]*5+["negedge clk","posedge clk2","negedge clk2"]
    for i in range(n):
        f=r.choice(B); x=[r.choice(sig) for _ in range(3)]; ck=r.choice(clks)
        if i and r.random()<.2: ck=f"{r.choice(['posedge','negedge'])} o{i-1}x[{r.randrange(8)}]"
        if r.random()<.1: ck+=f" iff {r.choice(sig)}[{r.randrange(8)}]"
        if f is gt.fdiv and " iff" in ck: pass
        d,o=f(r,i,*x,ck); body.append(d); body.append(f"wire [7:0] o{i}x = {o};"); sig+=[f"o{i}x"]*2
    r.shuffle(body) if r.random()<0 else None
    p=r.choice(["clk=2,clk2=2","clk=2,clk2=6@1","clk=4,clk2=6","clk=6@2,clk2=4@1","clk=2,clk2=4"])
    return f"//C {p} rst\n{gt.COMMON}module {name}(input clk, input clk2, input rst, input [7:0] a, input [7:0] b, input [7:0] c, output [{8*n-1}:0] y);\n"+"\n".join(body)+f"\nassign y = {{{','.join(f'o{i}x' for i in range(n))}}};\nendmodule\n"
