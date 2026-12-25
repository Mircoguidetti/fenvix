"""old-style Verilog: temporaries with = in clocked blocks, latches, vectors driven in pieces by assign and generate, instances in arrays, tasks, static functions, both edges, two clocks, equal copies, divisions"""
import random
def module(name,r):
    W=r.choice([4,8,8,16,32,40]); LG={4:2,8:3,16:4,32:5,40:5}[W]; body=[]; vis=["a","b","{a[0],b[%d:1]}"%(W-1)]; bits=["s","t","a[0]","b[1]"]; regs=[]; k=0
    def x(d=2):
        if d<=0 or r.random()<.2: return r.choice(vis) if r.random()<.88 else str(r.randrange(20))
        c=r.random(); e=lambda: x(d-1)
        if c<.45: return f"({e()} {r.choice(['+','-','&','|','^'])} {e()})"
        if c<.6: return f"({b1()} ? {e()} : {e()})"
        if c<.7: return f"({e()} {r.choice(['>>','<<'])} {r.choice(['n','1','2','n[1:0]'])})"
        if c<.75: return f"(~{e()})"
        if c<.8: return f"({e()} {r.choice(['/','%'])} {r.choice(['b','3','a'])})"
        if c<.88: return f"{{{r.choice(vis[:2])}[{W//2-1}:0], {r.choice(vis[:2])}[{W-1}:{W//2}]}}"
        return f"f({e()}, {e()})"
    def b1(): return r.choice(bits) if r.random()<.5 else f"({x(1)} {r.choice(['<','==','>','!='])} {x(0)})"
    clk=["posedge clk","posedge clk","negedge clk","posedge clk2"]
    body.append(f"function [{W-1}:0] f(input [{W-1}:0] p, q); integer j; begin f = 0; for (j=0;j<{W};j=j+1) f[j] = p[j] {r.choice('&|^')} q[{W-1}-j]; {r.choice(['if (p[0]) f = f + q;','f = f ^ (p >> 1);',''])} end endfunction")
    decl=f"reg [{W-1}:0] tk; task tt(input [{W-1}:0] p, output [{W-1}:0] o); begin o = p ^ {r.randrange(9)}; if (p[1]) o = o + 1; end endtask"; body.append(decl)
    for _ in range(r.randint(5,9)):
        k+=1; v=f"v{k}"; c=r.random(); D=f"[{W-1}:0]"; new=[v]
        if c<.12: body.append(f"reg {D} {v}; always @* if ({b1()}) {v} = {x()}; else if ({b1()}) {v} = {x(1)};" if r.random()<.5 else f"reg {D} {v}; always @* begin {v} = {x()}; if ({b1()}) {v}[{W//2-1}:0] = {x(1)}; {v}[n] = {b1()}; end")
        elif c<.2: body.append(f"reg {D} {v}; always_latch if ({r.choice(bits)}) {v} = {x()};")
        elif c<.32: body.append(f"wire {D} {v}; genvar g{k}; generate for (g{k}=0; g{k}<{W}; g{k}=g{k}+1) begin : G{k} "+r.choice([f"assign {v}[g{k}] = {vis[-1] if vis[-1][0]=='v' else 'a'}[g{k}] ^ {r.choice(['a','b'])}[{W-1}-g{k}];",f"if (g{k}==0) assign {v}[0] = {b1()}; else assign {v}[g{k}] = {v}[g{k}-1] & a[g{k}] | b[g{k}];",f"reg q; always @(posedge clk) q <= {r.choice(['a','b'])}[g{k}] ^ s; assign {v}[g{k}] = q;"])+" end endgenerate")
        elif c<.44: body.append(f"wire {D} {v}; assign {v}[{W//2-1}:0] = {x()}; assign {v}[{W-1}:{W//2}] = {x()};")
        elif c<.56:
            u=f"u{k}"; body.append(f"reg {D} {v}, {u}; always @({r.choice(clk)}) begin {u} = {x()}; {f'if ({b1()}) {u} = {u} + {x(1)};' if r.random()<.6 else ''} {v} <= {u} {r.choice('+^&')} {v}; end"); new=[v]+([u] if r.random()<.4 else [])
        elif c<.66: body.append(f"reg {D} {v}; always @({r.choice(clk)} or negedge rn) if (!rn) {v} <= {r.randrange(9)}; else begin {v} <= {x()}; if ({b1()}) {v}[n] <= {b1()}; end")
        elif c<.74:
            e=x(); u=f"u{k}"; ck=r.choice(clk); body.append(f"reg {D} {v}, {u}; always @({ck}) {v} <= {e}; always @({ck}) {u} <= {e};"); new=[v,u]
        elif c<.80: e=x(); u=f"u{k}"; body.append(f"wire {D} {v} = {e}; wire {D} {u} = {e};"); new=[v,u]
        elif c<.87: body.append(f"reg {D} {v}; always @* begin tt({x(1)}, {v}); if ({b1()}) tt({v}, {v}); end")
        elif c<.94: body.append(f"wire {D} {v}; sub{name} #(.W({W}),.K({r.randrange(4)})) i{k}(.clk({r.choice(['clk','clk','clk2'])}), .d({x(1)}), .e({r.choice(bits)}), .q({v}));")
        else: body.append(f"reg {D} m{k} [0:3]; always @({r.choice(clk)}) if ({b1()}) m{k}[n[1:0]] <= {x()}; wire {D} {v} = m{k}[{r.choice(['a','b'])}[1:0]];")
        vis+=new*2; bits.append(f"{v}[{r.randrange(W)}]")
    outs=[v for v in dict.fromkeys(vis) if v[0] in "vu"]
    sub=f"module sub{name} #(parameter W=8, K=0)(input clk, input [W-1:0] d, input e, output [W-1:0] q); generate if (K==0) assign q = e ? d : ~d; else if (K==1) begin reg [W-1:0] r; always @(posedge clk) if (e) r <= d; assign q = r; end else begin reg [W-1:0] r [0:K-1]; integer i; always @(posedge clk) begin r[0] <= d; for (i=1;i<K;i=i+1) r[i] <= r[i-1] + e; end assign q = r[K-1]; end endgenerate endmodule\n"
    return f"//C clk=2,clk2=6@1\nmodule {name}(input clk, clk2, rn, s, t, input [{LG-1}:0] n, input [{W-1}:0] a, b, {', '.join(f'output [{W-1}:0] o_{v}' for v in outs)});\n"+"\n".join(" "+z for z in body)+"\n"+"\n".join(f" assign o_{v} = {v};" for v in outs)+f"\nendmodule\n{sub}"
