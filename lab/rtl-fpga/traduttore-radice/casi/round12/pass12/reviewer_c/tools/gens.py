"""three generators of random circuits"""
def g_memw(name, r):
    W = r.choice([33, 40, 63, 64, 65, 66, 70, 95, 96, 97, 100, 128, 130]); N = r.choice([2, 3, 4, 8]); A = 3; sg = r.choice(["", " signed"]); V = r.choice([W, W, r.choice([33, 65, 70, 97])])
    reg = r.random() < .5; mv = f"v[{r.randrange(N)}]"
    def leaf():
        return r.choice([f"m[i%{N}]", f"m[j%{N}]", f"m[{r.randrange(N)}]", "x", "x", "z", "w", f"{W}'(i)", f"{W}'d{r.choice([0,1,3,2**33-1])}", f"{{{W}{{b}}}}", f"st.h", f"ar[j[0]]"])
    def one():
        return r.choice(["b", f"(x < {leaf()})", f"(m[i%{N}] == {leaf()})", f"m[j%{N}][{r.randrange(W)}]", f"({leaf()} > {leaf()})", f"^{leaf()}", f"(m[i%{N}] >= m[j%{N}])", f"$signed({leaf()}) < $signed({leaf()})"])
    def e(d=0):
        if d > 2 or r.random() < .15: return leaf()
        t = r.randrange(13); a = lambda: e(d + 1)
        return [lambda: f"({a()} + {a()})", lambda: f"({a()} - {a()})", lambda: f"(~{a()})", lambda: f"(-{a()})", lambda: f"({a()} << i)", lambda: f"({a()} >> {r.choice(['i', 'j', '1', '7', str(W-1)])})", lambda: f"({one()} ? {a()} : {a()})", lambda: f"({a()} {r.choice('&|^')} {a()})", lambda: f"($signed({a()}) >>> {r.choice(['j', '5', '33'])})", lambda: f"{W}'({a()} * {leaf()})", lambda: f"{W}'({one()})", lambda: f"{W}'({{{one()}, {a()}}})", lambda: f"f({a()}, {a()}, i)"][t]()
    out = [f"module {name}(input clk, input{sg} [{W-1}:0] x, input [{A-1}:0] i, j, input b, output logic{sg} [{W-1}:0] y, output logic [31:0] o, output logic c, output logic [{V-1}:0] t);",
           f"  logic{sg} [{W-1}:0] m [{N}]; logic{sg} [{W-1}:0] z, w; struct packed {{logic [{W-1}:0] h; logic [4:0] l;}} st; logic [{W-1}:0] ar [2];",
           f"  function automatic logic{sg} [{W-1}:0] f(input{sg} [{W-1}:0] p, q, input [2:0] s); logic{sg} [{W-1}:0] u; if (s[0]) u = p + q; else u = p; for (int k = 0; k < 2; k++) u = {{u[{W-2}:0], ^q}} ^ {W}'(s); return u; endfunction"]
    out.append(f"  always_ff @(posedge clk) begin m[i%{N}] <= {e()}; {'if (b) ' if r.random() < .5 else ''}m[j%{N}] <= {e()}; end")
    if r.random() < .5: out.append(f"  always_comb begin w = x; {'if (b)' if r.random() < .6 else ''} w[{r.randrange(W-8)} +: 8] = 8'({one()}); end")
    else: out.append(f"  assign w = {W}'({{x, {one()}}});")
    out.append(f"  always_ff @(posedge clk) z <= {e()};"); out.append(f"  always_ff @(posedge clk) begin st.l <= st.l + 5'({one()}); st.h <= {e()}; end")
    out.append(f"  always_comb begin ar[0] = {e(2)} + x; ar[1] = 0; if ({one().replace('ar[j[0]]', 'x')}) ar[1] = -m[i%{N}]; end".replace("ar[j[0]]", "x"))
    out.append(f"  assign y = {e()};"); out.append(f"  assign o = 32'({e()} >> {r.choice(['i', '3', str(max(0,W-20))])});"); out.append(f"  assign c = {one()} ^ {one()};"); out.append(f"  assign t = {V}'({e()});")
    return "\n".join(["//C clk=2"] + out + ["endmodule", ""])

def g_mid(name, r):
    """logic with variables of its own, wires read in the middle, functions with variables that some path does not write, bits of vectors that go around without a loop"""
    W = r.choice([4, 6, 8]); n = r.randrange(2, 5); H = [f"input clk, input [{W-1}:0] a, b, input [2:0] s, input g"]; B = []; outs = []
    pool = ["a", "b", f"{W}'(s)", "q0", "q1"]
    def x(k, d=0):
        if d > 1 or r.random() < .3: return r.choice(k)
        return r.choice([lambda: f"({x(k,d+1)} {r.choice(['+','-','&','|','^'])} {x(k,d+1)})", lambda: f"({c(k)} ? {x(k,d+1)} : {x(k,d+1)})", lambda: f"(~{x(k,d+1)})", lambda: f"fn({x(k,d+1)}, {c(k)})", lambda: f"({x(k,d+1)} >> s[1:0])", lambda: f"fs({x(k,d+1)}, {c(k)})"])()
    def c(k): return r.choice(["g", f"s[{r.randrange(3)}]", f"({r.choice(k)} == {r.choice(k)})", f"({r.choice(k)} < {r.choice(k)})"])
    au = lambda: r.choice(["automatic ", "automatic ", "static "])   # noqa: E731
    for p in range(n):
        o = f"y{p}"; outs.append(o); k = list(pool); t = f"t{p}"; w = f"w{p}"; st = []
        B.append(f"  logic [{W-1}:0] {t}, {w};"); B.append(f"  assign {w} = {x(k + [t], 1)};")
        a1 = au(); loc = f"u{p}"; st.append(f"{t} = {x(k)};")
        for _ in range(r.randrange(1, 5)):
            z = r.randrange(9)
            if z == 0: st.append(f"if ({c(k)}) begin {loc} = {x(k + [t])}; {t} = {t} ^ {loc}; end")
            elif z == 1: st.append(f"for (int i{p} = 0; i{p} < {W}; i{p}++) {t}[i{p}] = {t}[{W-1}-i{p}] ^ {r.choice(k[:2])}[i{p}];")
            elif z == 2: st.append(f"{loc} = {x(k + [t])}; {t} = {loc} + {t};")
            elif z == 3: st.append(f"case (s) 3'd1: {t} = {x(k + [t])}; 3'd2, 3'd3: {t}[{r.randrange(W)}] = {c(k)}; default: ; endcase")
            elif z == 4: st.append(f"if ({c(k)}) {t}[{W-1}:{W//2}] = {W-W//2}'({x(k)});")
            elif z == 5: st.append(f"for (int i{p} = 0; i{p} < 3; i{p}++) begin if ({r.choice(k[:2])}[i{p}]) break; {t} = {t} + 1; end")
            elif z == 6: st.append(f"{o} = {x(k + [t])}; {t} = {o} ^ {x(k)};")
            elif z == 7: st.append(f"{t} = fn({t}, {c(k)});")
            else: st.append(f"{t}[s[0] +: 2] = {t}[s[2:1] +: 1] + 2'd1;")
        st.append(f"{o} = {t} + {r.choice([w, w, x(k)])};")
        if r.random() < .3: st.append(f"{t} = {x(k)};")
        B.append(f"  always_comb begin : k{p} {a1}logic [{W-1}:0] {loc}; {' '.join(st)} end"); pool += [o, w] if r.random() < .7 else [o]
    B.append(f"  logic [{W-1}:0] q0, q1; always_ff @(posedge clk) begin automatic logic [{W-1}:0] v; if (g) v = a; else v = q1; q0 <= v ^ {x(pool)}; end always_ff @(posedge clk) q1 <= {x(pool)};")
    F = [f"  function automatic logic [{W-1}:0] fn(input [{W-1}:0] p, input h); logic [{W-1}:0] u; if (h) u = p + 1; return h ? u : p; endfunction",
         f"  function automatic logic [{W-1}:0] fs(input [{W-1}:0] p, input h); logic [{W-1}:0] u; u = p; if (h) begin for (int i = 0; i < 2; i++) u = {{u[0], u[{W-1}:1]}}; return u; end return u & p; endfunction"]
    return "\n".join(["//C clk=2", f"module {name}({H[0]}, output logic [{W-1}:0] {', '.join(outs)}, qa, qb);", *F, *B, "  assign qa = q0, qb = q1;", "endmodule", ""])

def g_name(name, r):
    """clocked processes, = and <=, names that look like the copies of Verilator, instances with a parameter, loops over arrays"""
    W = r.choice([3, 8, 33, 65]); N = r.choice([3, 4, 5]); D = r.choice([2, 4, 6]); names = ["q", "q_1", "q_1_0", "q_v0", "q__0"]; r.shuffle(names); a, b, c2 = names[:3]
    def x(d=0):
        L = ["d", "e", a, b, c2, f"p[{r.randrange(D)}]", "p[k]", f"{W}'(k)"]
        if d > 1: return r.choice(L)
        return r.choice([lambda: r.choice(L), lambda: f"({x(d+1)} {r.choice(['+','-','^','&','|'])} {x(d+1)})", lambda: f"({r.choice(['h','k[0]',f'{a}[0]'])} ? {x(d+1)} : {x(d+1)})"])()
    lp = r.choice([f"for (int i = 1; i < {D}; i++) p[i] <= p[i-1] ^ {x()};", f"for (int i = {D-1}; i > 0; i--) p[i] <= p[i-1];", f"for (int i = 0; i < {D}; i++) if (k != i) p[i] <= p[(i+1)%{D}] + {W}'(i);", f"for (int i = 0; i < {D}; i++) begin p[i] <= p[i] + d; if (p[i][0]) p[i] <= {x()}; end",
                   f"for (int i = 0; i < {N}; i++) p[k%{D}] <= p[k%{D}] + {W}'(i);", f"for (int i = 0; i < {D}; i++) for (int z = 0; z < {W}; z++) p[i][z] <= p[(i+1)%{D}][({W-1})-z] ^ d[z];", f"for (int i = 0; i < {D}; i++) begin tmp = p[i]; p[i] <= tmp ^ {x()}; end"])
    out = ["//C clk=2", f"module {name}_s #(parameter P = 1) (input clk, input [{W-1}:0] d, input h, output logic [{W-1}:0] {a});", f"  logic [{W-1}:0] {b}, {c2}; always_ff @(posedge clk) begin if (h) {b} <= d + {W}'(P); {a} <= {b}; end", f"  always_ff @(posedge clk) {c2} <= {a} - {b};", "endmodule",
           f"module {name}(input clk, input [{W-1}:0] d, e, input h, input [1:0] k, output logic [{W-1}:0] o, r0, r1, output logic [{W-1}:0] {a}, {b}, {c2});", f"  logic [{W-1}:0] p [{D}]; logic [{W-1}:0] tmp;",
           f"  {name}_s #({r.randrange(5)}) u(.clk, .d({x()}), .h, .{a}(r0)); {name}_s #({r.randrange(5)}) {r.choice(['u_1', 'v', a + '_u'])}(.clk, .d(r0 ^ {x()}), .h(~h), .{a}(r1));"]
    out.append(f"  always_ff @(posedge clk) begin {'if (h) begin p[k%'+str(D)+'] <= '+x()+'; end else ' if r.random() < .5 else ''}begin {lp} end end")
    out.append(f"  always_ff @(posedge clk) begin {a} <= {x()}; {f'if (h) {a}[0] <= {b}[0];' if r.random() < .5 else ''} end"); out.append(f"  always_ff @(posedge clk) begin {b} <= {x()}; {f'{c2} <= {x()};' if (one := r.random() < .5) else ''} end")
    if not one: out.append(f"  always_ff @(posedge clk) if (k[1]) {c2} <= {x()}; else {c2} <= {c2} + {a};")
    out.append(f"  assign o = p[k%{D}] ^ p[{D-1}];"); return "\n".join(out + ["endmodule", ""])

def g_priv(name, r):
    """bits of a few vectors that go around for Verilator but not for real, made by processes with variables of their own that some path does not write (latches for nobody), and real latches and registers next to them"""
    W = r.choice([4, 6, 8]); nv = r.choice([1, 2, 2]); bits = [f"v{k}[{i}]" for k in range(nv) for i in range(W)]; r.shuffle(bits); known = [f"a[{i}]" for i in range(4)] + ["b[0]", "b[1]", "q[0]", "q[1]"]; out = []; k = 0
    e = lambda: r.choice([lambda: r.choice(known[-8:]), lambda: f"({r.choice(known)} ^ {r.choice(known)})", lambda: f"({r.choice(known)} & ~{r.choice(known)})", lambda: f"({r.choice(known)} | {r.choice(known)})", lambda: f"fp({r.choice(known)}, {r.choice(known)})", lambda: f"fq({{{r.choice(known)}, {r.choice(known)}, {r.choice(known)}}})"])()
    while bits:
        n = min(len(bits), r.randrange(1, 4)); mine = [bits.pop() for _ in range(n)]; z = r.randrange(9); c = e(); t = f"u{k}"
        if z == 0: body = f"always_comb begin automatic logic [{n-1}:0] {t}; if ({c}) {t} = {{{', '.join(e() for _ in mine)}}}; {{{', '.join(mine)}}} = {c} ? {t} : {{{', '.join(e() for _ in mine)}}}; end"
        elif z == 1: body = f"always_comb begin : k{k} logic {t}; {t} = {e()}; " + " ".join(f"{m} = {t} ^ {e()};" for m in mine) + " end"
        elif z == 2: body = f"always_comb begin : k{k} logic {t}; if ({c}) begin {t} = {e()}; " + " ".join(f"{m} = {t};" for m in mine) + " end else begin " + " ".join(f"{m} = {e()};" for m in mine) + " end end"
        elif z == 3: body = f"integer i{k}; always_comb begin " + " ".join(f"{m} = {e()};" for m in mine) + f" if ({c}) for (i{k} = 0; i{k} < 2; i{k} = i{k} + 1) {mine[0]} = {mine[0]} ^ a[i{k}]; end"
        elif z == 4: body = f"always_comb begin : k{k} logic [1:0] {t}; case ({{{c}, {e()}}}) 2'd0: {t} = {{{e()}, {e()}}}; 2'd1: {t}[0] = {e()}; default: ; endcase " + " ".join(f"{m} = {c} ? {e()} : {t}[0];" for m in mine) + " end"
        elif z == 5 and r.random() < .5: body = " ".join(f"always_latch if ({c}) {m} = {e()};" for m in mine)
        elif z == 6: body = f"always_comb tk({e()}, {e()}, {mine[0]});" + "".join(f" assign {m} = {e()};" for m in mine[1:])
        else: body = " ".join(f"assign {m} = {e()};" for m in mine)
        out.append("  " + body); known += mine; k += 1
    r.shuffle(out)
    return "\n".join(["//C clk=2", f"module {name}(input clk, input [3:0] a, input [1:0] b, output logic [{W-1}:0] {', '.join(f'y{i}' for i in range(nv))}, output logic [1:0] qo, output logic l);", "".join(f"  logic [{W-1}:0] v{i}; assign y{i} = v{i};" for i in range(nv)), "  logic [1:0] q; assign qo = q;",
        "  function automatic logic fp(input p, x); logic u; if (p) u = x; return p ? u : ~x; endfunction", "  function automatic logic fq(input [2:0] p); logic u; for (int i = 0; i < 3; i++) begin if (p[i]) begin u = p[(i+1)%3]; break; end end return |p ? u : 1'b0; endfunction",
        "  task automatic tk(input p, x, output logic o); logic u; if (x) u = p; o = x & u; endtask", *out, f"  always_ff @(posedge clk) begin q[0] <= {e()}; if (b[1]) q[1] <= {e()}; end", f"  always_latch if (b[0]) l = {e()};", "endmodule", ""])
