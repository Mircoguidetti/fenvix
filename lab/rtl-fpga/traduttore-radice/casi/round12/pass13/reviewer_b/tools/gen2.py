"""my generator 2: rare syntax on ordinary circuits; each block has its own output and random numbers"""
import random
def make(name, r):
    W=r.choice((3,4,7,8,12,16,24,33,64,72)); top=[]; subs=[]; outs=[]; k=0
    c=lambda w=W: f"{w}'d{r.randrange(1<<min(w,12))}"
    src=["a","b","(a^b)","(a+b)","~a"]
    d=lambda: r.choice(src+outs2+[c()])
    outs2=[]
    P=lambda n:r.choice(n)
    def loops(q):
        n=P((5,W,70,100,W+2)); n2=min(n,W); kind=r.randrange(7); rhs=P((f"a[j%{W}]",f"{q}[(j+1)%{W}]",f"a[j%{W}] ^ {q}[j%{W}]",f"b[j%{W}] & e")); op=P(("<=","<=","="))
        t=f"{q}[j%{W}] {op} {rhs};" if n!=W else f"{q}[j] {op} {rhs};"
        if r.random()<.3: t=f"if (b[j%{W}]) "+t
        if kind==0: l=f"for (int j=0;j<{n};j++) begin {t} end"
        elif kind==1: l=f"for (int j={n-1};j>=0;j--) begin {t} end"
        elif kind==2: l=f"begin int j; j=0; while (j<{n}) begin {t} j=j+1; end end"
        elif kind==3: l=f"for (int j=0;j<{n};j+=2) begin {t} end"
        elif kind==4: l=f"for (int j=0;j<{n};j++) begin if (a[j%{W}] {P(('==','&'))} e) {P(('continue','break'))}; {t} end"
        elif kind==5: l=f"begin int j; j=0; repeat({n}) begin {t} j++; end end"
        else: l=f"begin int j; j=0; do begin {t} j++; end while (j<{n}); end"
        ini=P(("",f"initial {q} = {c()};",f"logic dmy{q}; initial dmy{q} = 1;"))
        ini=f"initial {q} <= {c()};" if r.random()<0 else ini
        pre=f"{q} {op} {d()};" if r.random()<.3 else ""
        return f"logic [{W-1}:0] {q}; {ini} always_ff @(posedge clk) begin {pre} {l} end".replace("begin int j;","begin automatic int j;")
    def fore(q):
        n=P((2,3,4)); m=P((2,4,8)); return f"logic [{n-1}:0][{m-1}:0] p{q}; logic [{n*m-1}:0] {q}x; always_ff @(posedge clk) foreach (p{q}[x,y]) p{q}[x][y] <= a[(x*{m}+y)%{W}] ^ p{q}[({n}-1)-x][y]; assign {q}x = p{q}; wire [{W-1}:0] {q} = {q}x;"
    def inside(q): return f"logic [{W-1}:0] {q}; always_comb if (a inside {{{c()}, [{r.randrange(3)}:{r.randrange(3,7)}], b}}) {q} = {d()}; else {q} = {d()} >> 1;"
    def casez(q):
        w=min(W,5); it=" ".join(f"{w}'b{''.join(P('01??') for _ in range(w))}: {q} {{op}} {d()};" for _ in range(3)); f=r.random()<.5; k=P(("casez","casex","unique casez","priority casez","unique0 casez"))
        de=f"default: {q} {{op}} {d()};" if not f or r.random()<.7 or "u" in k[:2] or 1 else ""
        return f"logic [{W-1}:0] {q}; "+(f"always_ff @(posedge clk)" if f else "always_comb")+f" {k} (a[{w-1}:0]) {it} {de} endcase".replace("{op}","<=" if f else "=") if 0 else (f"logic [{W-1}:0] {q}; "+("always_ff @(posedge clk)" if f else "always_comb")+f" {k} (a[{w-1}:0]) {it} {de} endcase").replace("{op}","<=" if f else "=")
    def stream(q): n=P((1,2,3,4)); n=n if W%n==0 else 1; x=P(('a','b')); return f"wire [{W-1}:0] {q} = " + "{<<" + str(n) + "{" + x + "}};"
    def struct(q):
        x=r.randrange(1,W); y=W-x
        if y<1: return fore(q)
        return f"typedef struct packed {{logic [{x-1}:0] h; logic [{y-1}:0] l;}} T{q}; T{q} s{q}, n{q}; always_comb begin n{q} = s{q}; if (e) n{q}.h = {d()}; else n{q}.l[{r.randrange(y)}] = a[0]; n{q}.l = n{q}.l + 1; end always_ff @(posedge clk or negedge rn) if (!rn) s{q} <= '{{h:{r.randrange(2)}, default:0}}; else s{q} <= n{q}; wire [{W-1}:0] {q} = s{q};"
    def union(q): return f"typedef union packed {{logic [{W-1}:0] v; struct packed {{logic t; logic [{W-2}:0] r;}} f;}} U{q}; U{q} u{q}; always_ff @(posedge clk) begin u{q}.v <= {d()}; if (e) u{q}.f.t <= b[0]; end wire [{W-1}:0] {q} = u{q}.f.r;"
    def tri(q): return f"wire [{W-1}:0] {q}; assign {q} = e ? {d()} : 'z; assign {q} = e ? 'z : {d()};"
    def arr(q):
        n=P((2,3,4,5,8)); return f"logic [{W-1}:0] m{q} [{P((f'0:{n-1}',f'{n-1}:0',f'{n}',f'1:{n}'))}]; logic [2:0] c{q} = 1; always_ff @(posedge clk) begin c{q} <= c{q} == {n-1} ? 1 : c{q} + 1; if (e) m{q}[c{q}] <= {d()}; else for (int j=1;j<{n};j++) m{q}[j] <= {d()} + j; end wire [{W-1}:0] {q} = m{q}[c{q}];"
    def rev(q): lo=r.randrange(1,6); return f"logic [{lo}:{lo+W-1}] v{q}; always_ff @(posedge clk) begin v{q} <= {d()}; v{q}[b[{min(W,2)-1}:0]+{lo}] <= e; end wire [{W-1}:0] {q} = {{v{q}[{lo+W//2}:{lo+W-1}], v{q}[{lo} +: {W//2}]}};"
    def sub(q):
        t=r.randrange(3); m=f"{name}_{q}"
        subs.append(f"module {m} #(parameter W=8, parameter type T=logic [W-1:0], parameter int N=2)(input logic clk, input T d [N], output T q); T s; always_comb begin s = '0; for (int j=0;j<N;j++) s = s {P(('+','^','-'))} d[j]; end always_ff @(posedge clk) q <= s; endmodule")
        n=P((1,2,3,5)); return f"logic [{W-1}:0] {q}, d{q}[{n}]; always_comb begin "+" ".join(f"d{q}[{j}] = {d()};" for j in range(n))+f" end {m} #(.W({W}), .N({n})) u{q}(.d(d{q}), .q({q}), .*);"
    def task(q): return f"logic [{W-1}:0] {q}, t{q}; task automatic k{q}(input logic [{W-1}:0] x, inout logic [{W-1}:0] y); if (x > y) begin y = x; return; end y = y - x; endtask always_ff @(posedge clk) begin k{q}({d()}, t{q}); k{q}({d()}, t{q}); {q} <= t{q}; end"
    def funcs(q): return f"function automatic logic [{W-1}:0] f{q}(logic [{W-1}:0] x, int n = {r.randrange(1,4)}); for (int j=0;j<n;j++) begin if (x[0]) x = (x >> 1) ^ {c()}; else x >>= 1; if (x == b) return ~x; end return x; endfunction logic [{W-1}:0] {q}; always_ff @(posedge clk) if (e) {q} <= f{q}({d()}); else {q} <= f{q}({d()}, {r.randrange(6)});"
    def enum(q): return f"typedef enum logic [1:0] {{I{q},R{q},D{q}={P((2,3))}}} E{q}; E{q} s{q}; logic [{W-1}:0] {q}; always_ff @(posedge clk or negedge rn) if (!rn) begin s{q} <= I{q}; {q} <= 0; end else case (s{q}) I{q}: if (e) s{q} <= s{q}.next(); R{q}: begin {q} <= {q} + {d()}; s{q} <= D{q}; end default: s{q} <= I{q}; endcase"
    def signs(q): return f"logic signed [{W-1}:0] x{q}, y{q}; logic signed [{2*W-1}:0] z{q}; always_ff @(posedge clk) begin x{q} <= {d()}; y{q} <= {d()}; z{q} <= x{q} {P(('*','/','%','+','-','>>>'))} {P((f'y{q}',f'(y{q} >>> 1)',f'$signed({{1{chr(39)}b0,e}})'))}; end wire [{W-1}:0] {q} = z{q} >>> {r.randrange(W)};"
    def latch(q): return f"logic [{W-1}:0] {q}; always_latch begin if (!rn) {q} = 0; else if ({P(('e','!clk','clk'))}) {q} = {d()}; end"
    def past(q): return f"logic [{W-1}:0] {q}; always_ff @(posedge clk) {q} <= {P((f'$past({d()})',f'$past({d()},2)',f'{{$rose(e),$fell(e),$stable(a)}}'))};"
    def twod(q): return f"logic [3:0][{W-1}:0] t{q}; always_ff @(posedge clk) begin t{q}[b[1:0]] <= {d()}; t{q}[a[1:0]][{r.randrange(W)}] <= e; end wire [{W-1}:0] {q} = t{q}[{{e,a[0]}}] ^ t{q}[3:2];"
    def gen(q): return f"wire [{W-1}:0] {q}; genvar g{q}; generate for (g{q}=0; g{q}<{W}; g{q}=g{q}+1) begin : G{q} if (g{q}%{P((2,3))}==0) begin logic x; always_ff @(posedge clk) x <= a[g{q}]; assign {q}[g{q}] = x; end else assign {q}[g{q}] = {P(('b','a'))}[g{q}] ^ G{q}[g{q}-g{q}%{2}].x; end endgenerate" if 0 else f"wire [{W-1}:0] {q}; for (genvar g=0; g<{W}; g++) begin : G{q} logic x; if (g%2==0) always_ff @(posedge clk) x <= a[g]; else assign x = b[g] ^ G{q}[g-1].x; assign {q}[g] = x; end"
    for _ in range(r.choice((1,2,3,4))):
        q=f"q{k}"; k+=1; top.append(" "+P((loops,loops,loops,fore,inside,casez,stream,struct,union,tri,arr,rev,sub,task,funcs,enum,signs,latch,past,twod,gen))(q)); outs.append(q); outs2.append(q)
    return "\n".join(subs+[f"module {name}(input clk, rn, e, input [{W-1}:0] a, b, "+", ".join(f"output [{W-1}:0] o{q}" for q in outs)+");",*top,*[f" assign o{q} = {q};" for q in outs],"endmodule"])+"\n"
