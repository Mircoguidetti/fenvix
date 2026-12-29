"""random circuits made of pieces, each one with a form of the language in a common use; what a piece gives goes into the next ones"""
import random
def make(n, r):
    decl, body, outs, pk, mods = [], [], [], [], []; k = [0]
    pool = {"a": 8, "b": 8, "c": 16, "d": 32}; sgn = {"s": 8, "t": 16}; bits = ["e", "f", "g"]
    def new(p): k[0] += 1; return f"{p}{k[0]}"
    def src(w=None):
        """an expression of w bits without a sign"""
        x = r.choice(list(pool)); wx = pool[x]
        if w is None: return x, wx
        if wx == w: return x if r.random() < .7 else f"({x} {r.choice('+-^&|')} {w}'d{r.getrandbits(min(w,16))%(1<<w)})"
        if wx > w: q = r.randrange(wx - w + 1); return f"{x}[{q} +: {w}]" if r.random() < .5 else f"{x}[{q+w-1}:{q}]"
        return r.choice([f"{w}'({x})", f"{{{w-wx}'d{r.getrandbits(w-wx) if w-wx<20 else 5}, {x}}}", f"{{{x}, {w-wx}'b0}}"])
    def ss(w):
        x = r.choice(list(sgn)); wx = sgn[x]
        return x if wx == w else f"{w}'({x})" if wx < w else f"$signed({x}[{w-1}:0])"
    def bit():
        q = r.random()
        if q < .5: return r.choice(bits)
        x, w = src(); 
        return r.choice([f"{x}[{r.randrange(w)}]", f"(^{x})", f"(&{x}[{min(w,4)-1}:0])", f"({x} == {w}'d{r.getrandbits(3)})", f"!{r.choice(bits)}", f"({r.choice(bits)} & {r.choice(bits)})", f"({src(4)} > {src(4)})"])
    def out(name, w, typ="logic", signed=False, keep=True):
        decl.append(f"  output {typ} {'signed ' if signed else ''}[{w-1}:0] {name}")
        if keep: later.append((name, w, signed))
    ff = lambda en="": r.choice(["always_ff @(posedge clk)", "always_ff @(posedge clk)", "always @(posedge clk)", "always_ff @(negedge clk)", "always_ff @(posedge ck2)"])
    later = []
    def p_struct():
        t, y, z = new("st"), new("y"), new("z"); u = r.choice(["", "signed "])
        pk.append(f"typedef struct packed {{logic {u}[4:0] x; struct packed {{logic [2:0] u; logic v;}} in; logic [1:0][2:0] w;}} {t};")
        q = new("q"); i = src(1); body.append(f"  {t} {q}; {ff()} if ({bit()}) {q} <= '{{x: {src(5)}, in: '{{u: {src(3)}, v: {bit()}}}, w: '{{{src(3)}, {src(3)}}}}}; else if ({bit()}) begin {q}.in.u <= {q}.in.u {r.choice('+-^')} {src(3)}; {q}.w[{i}] <= {q}.x[{r.randrange(3)} +: 3]; end else {q}.x <= {r.choice([q+'.x + 1', '-'+q+'.x', q+'.x >>> 1'])};")
        out(y, 15); out(z, 8); body.append(f"  assign {y} = {q}; assign {z} = {r.choice([q+'.x', '8\'('+q+'.x)', '{'+q+'.in, '+q+'.in.u, '+q+'.x[0]}', q+'.w[1] + '+q+'.w[0]', q+'.x * '+q+'.in'])};")
    def p_union():
        t, y, q = new("un"), new("y"), new("q"); pk.append(f"typedef union packed {{logic [15:0] h; logic [1:0][7:0] b; struct packed {{logic [3:0] op; logic signed [5:0] im; logic [5:0] rd;}} f;}} {t};")
        body.append(f"  {t} {q}; always_comb begin {q}.h = {src(16)}; if ({bit()}) {q}.b[{bit()}] = {src(8)}; if ({q}.f.op {r.choice(['==','<','>='])} {src(4)}) {q}.f.im = {q}.f.im {r.choice(['+','-','>>>'])} {r.choice(['1','2',q+'.f.rd[1:0]'])}; end")
        out(y, 16); body.append(f"  assign {y} = {r.choice([q, q+'.h', '16\'('+q+'.f.im)', q+'.f.im * '+q+'.f.im'])};")
    def p_enum():
        t, q, y = new("en"), new("q"), new("y"); N = r.choice([3, 4, 5, 6]); w = 3; vals = r.sample(range(8), N); names = [f"{t.upper()}_{c}" for c in "ABCDEF"[:N]]
        pk.append(f"typedef enum logic [{w-1}:0] {{{', '.join(f'{a} = {v}' for a, v in zip(names, vals))}}} {t};")
        body.append(f"  {t} {q}, {q}n; {ff()} if ({r.choice(['rst', '!rst'])}) {q} <= {names[0]}; else {q} <= {q}n;")
        arms = " ".join(f"{', '.join(g)}: {r.choice([f'if ({bit()}) {q}n = {r.choice(names)};', f'{q}n = {bit()} ? {r.choice(names)} : {r.choice(names)};', f'begin if ({bit()}) {q}n = {r.choice(names)}; else if ({bit()}) {q}n = {t}\'({src(3)}); end'])}" for g in ([[x] for x in names[:-1]] if r.random() < .7 else [names[:2], names[2:3]]))
        body.append(f"  always_comb begin {q}n = {q}; {r.choice(['unique case','case','priority case','unique0 case'])} ({q}) {arms} default: {q}n = {names[0]}; endcase end")
        out(y, 3); body.append(f"  assign {y} = {q};")
    def p_func():
        fn, y = new("fn"), new("y"); w = r.choice([4, 8, 12]); 
        kind = r.randrange(6)
        b = [f"for (int i = 0; i < {w}; i++) {fn}[i] = x[{w-1}-i] ^ p[i];",
             f"{fn} = '0; for (int i = {w-1}; i >= 0; i--) begin if (x[i]) begin {fn} = {w}'(i); break; end if (p[i]) continue; {fn} = {fn} + 1; end",
             f"logic [{w}:0] t; t = x + p; if (t[{w}]) return '1; {fn} = t[{w-1}:0];",
             f"{w}'(1); if (x < p) return x; else if (x == p) return p - 1; return x - p;".split("; ",1)[1],
             f"int j; j = 0; {fn} = x; while (j < 3) begin {fn} = {{{fn}[{w-2}:0], {fn}[{w-1}] ^ p[j]}}; j++; end",
             f"case (x[1:0]) 0: {fn} = p; 1: {fn} = ~p; 2: {fn} = p << x[2:0]; default: {fn} = p * x; endcase"][kind]
        pk.append(f"function automatic logic [{w-1}:0] {fn}(input logic [{w-1}:0] x, p{r.choice([' = 3', ''])}); {b} endfunction")
        out(y, w); q = f"{fn}({src(w)}, {src(w)})"; q = r.choice([q, f"{fn}(.p({src(w)}), .x({src(w)}))", f"{fn}({q}, {src(w)})"])
        body.append(r.choice([f"  assign {y} = {q};", f"  {ff()} {y} <= {q};", f"  always_comb begin {y} = {src(w)}; if ({bit()}) {y} = {q}; end"]))
    def p_task():
        tk, y, z = new("tk"), new("y"), new("z"); w = r.choice([5, 8]); body.append(f"  task automatic {tk}(input logic [{w-1}:0] x, input logic m, output logic [{w-1}:0] o, output logic v); o = m ? x + 1 : x - 1; v = o {r.choice(['<','==','>'])} x; endtask")
        out(y, w); out(z, 1); body.append(r.choice([f"  always_comb {tk}({src(w)}, {bit()}, {y}, {z}[0]);", f"  logic [{w-1}:0] {tk}_o; logic {tk}_v; always_ff @(posedge clk) begin {tk}({src(w)}, {bit()}, {tk}_o, {tk}_v); {y} <= {tk}_o; if ({tk}_v) {z} <= ~{z}; end"]))
    def p_inside():
        y = new("y"); w = 8; out(y, 4); x = src(8); K = lambda: f"8'd{r.getrandbits(8)}"; lo = r.randrange(200)
        body.append(f"  always_comb begin {y}[0] = {x} inside {{{K()}, [{lo}:{lo+r.randrange(50)}], 8'b1?0?_01??}}; {y}[1] = {x} ==? 8'b{r.getrandbits(4):04b}??1?; {y}[3:2] = 0; case ({src(8)}) inside {K()}, [8'd{lo}:8'd{lo+20}]: {y}[3:2] = 1; 8'b??10????: {y}[3:2] = 2; default: {y}[3:2] = {src(2)}; endcase end")
    def p_mem():
        m, y = new("m"), new("y"); w = r.choice([6, 8, 13, 32]); a = r.choice([2, 3, 4]); D = r.choice([1 << a, (1 << a) - 1]); wr = ff()
        x = r.choice([f"if ({bit()}) {m}[{src(a)}] <= {src(w)};", f"if ({bit()}) {m}[{src(a)}] <= {src(w)}; else if ({bit()}) {m}[{src(a)}][{r.randrange(w-3)} +: 3] <= {src(3)};", f"for (int i = 0; i < {D}; i++) if ({src(a)} == i) {m}[i] <= {m}[i] + {src(w)}; else if ({bit()}) {m}[i] <= {m}[i] ^ i;", f"begin {m}[{src(a)}] <= {src(w)}; if ({bit()}) {m}[{src(a)}] <= {m}[{src(a)}]; end"])
        body.append(f"  logic [{w-1}:0] {m} [{r.choice([str(D), f'0:{D-1}', f'{D-1}:0'])}]; {wr} {x}"); out(y, w)
        body.append(r.choice([f"  assign {y} = {m}[{src(a)}];", f"  {ff()} if ({bit()}) {y} <= {m}[{src(a)}];", f"  always_comb begin {y} = '0; foreach ({m}[i]) if ({src(a)} != i) {y} = {y} {r.choice('^+|')} {m}[i]; end"]))
    def p_md():
        q, y = new("q"), new("y"); p, w = r.choice([(4, 4), (3, 5), (2, 8), (4, 3)]); aw = 2 if p > 2 else 1; o = r.choice([f"[{p-1}:0]", f"[0:{p-1}]"])
        body.append(f"  logic {o}[{w-1}:0] {q}; {ff()} if (rst) {q} <= {r.choice(['0', chr(39)+'1', '{'+str(p)+'{'+src(w)+'}}'])}; else begin {q}[{src(aw)}] <= {src(w)}; if ({bit()}) {q}[{r.randrange(p)}][{src(1)}] <= {bit()}; end")
        out(y, w); body.append(f"  assign {y} = {r.choice([f'{q}[{src(aw)}]', f'{q}[{r.randrange(p)}] - {q}[{r.randrange(p)}]', f'{q}[{r.randrange(p)}][{w-1} -: 2] + {q}[{src(aw)}]'])};")
    def p_gen():
        g, y = new("ge"), new("y"); N = r.choice([3, 4, 6]); w = r.choice([4, 6]); out(y, w); m = new("sub_"); v = r.choice(["W'(ID)", "W'(ID*3)", "'0", "W'(1 << ID)"]); op = r.choice("+-^|&")
        mods.append(f"module {m}_{n} #(parameter int W = 4, ID = 0, parameter type T = logic [W-1:0])(input logic clk, input T x, input logic e, output T y); T q; always_ff @(posedge clk) if (e) q <= x {op} {v}; else q <= {{q[0], q[W-1:1]}}; if (ID % 2) assign y = q; else assign y = e ? x : q; endmodule")
        body.append(f"  logic [{w-1}:0] {g}_v [{N+1}]; assign {g}_v[0] = {src(w)}; for (genvar i = 0; i < {N}; i++) begin : {g} logic l; if (i == {r.randrange(N)}) assign l = {bit()}; else assign l = {src(N)}[i]; {m}_{n} #(.W({w}), .ID(i{r.choice(['', '+1'])})) u (.clk, .x({g}_v[i]), .e(l), .y({g}_v[i+1])); end assign {y} = {g}_v[{N}]{r.choice(['', f' ^ {g}[{r.randrange(N)}].u.q', f' + {w}\'({g}[0].l)'])};".replace(f"{src(N)}[i]", "d[i]") if False else
                    f"  logic [{w-1}:0] {g}_v [{N+1}]; logic [{N-1}:0] {g}_e; assign {g}_e = {src(N)}; assign {g}_v[0] = {src(w)}; for (genvar i = 0; i < {N}; i++) begin : {g} logic l; if (i == {r.randrange(N)}) assign l = {bit()}; else assign l = {g}_e[i]; {m}_{n} #(.W({w}), .ID(i{r.choice(['', '+1'])})) u (.clk, .x({g}_v[i]), .e(l), .y({g}_v[i+1])); end assign {y} = {g}_v[{N}]{r.choice(['', f' ^ {g}[{r.randrange(N)}].u.q', f' + {w}' + chr(39) + f'({g}[0].l)'])};")
    def p_arith():
        y, z = new("y"), new("z"); w = r.choice([8, 16, 20]); out(y, w, signed=True); out(z, w)
        x, u = ss(r.choice([8, 16])), ss(r.choice([8, 16])); K = r.choice(["-3", "5", "-1", "8'sd7", "16'sh8000"])
        body.append(f"  assign {y} = {r.choice([f'{x} * {u}', f'{x} / {K}', f'{x} % {K}', f'{x} - {u}', f'({x} + {u}) >>> 1', f'{x} < {u} ? {x} : {u}', f'-{x}', f'{x} >>> {src(3)}', f'{x} * {K} + {u}', f'$signed({src(5)}) + {x}', f'({x} <<< 2) - {src(4)}'])};")
        body.append(f"  assign {z} = {r.choice([f'{src(8)} * {src(8)}', f'{src(8)} / {src(3)}', f'{src(16)} % 10', f'{src(8)} - {src(8)}', f'({src(8)} + {src(8)}) >> 1', f'{src(4)} ** 2', f'{x} + {src(8)}', f'$countones({src(16)})', f'{{2{{{src(4)}}}}} + {src(8)}', f'({x} > {src(8)}) + ({x} > {u})', f'$clog2({src(8)})'])};")
    def p_latch():
        q, y = new("q"), new("y"); out(y, 4); body.append(f"  always_latch if ({r.choice(['!clk', bit()])}) {y} = {src(4)};")
    def p_gate():
        q, y = new("gk"), new("y"); out(y, 6); body.append(f"  logic {q}_l; wire {q}; always_latch if (!clk) {q}_l = {bit()}; assign {q} = clk & {q}_l; always_ff @(posedge {q}{r.choice(['', ' or posedge rst'])}) if (rst) {y} <= {r.choice(['0','6'+chr(39)+'h2a'])}; else {y} <= {y} {r.choice('+-^')} {src(6)};")
    def p_div():
        q, y = new("dv"), new("y"); out(y, 5); body.append(f"  logic [1:0] {q}; always_ff @(posedge clk) {q} <= {q} + 1; always_ff @(posedge {q}[{r.randrange(2)}]) if ({bit()}) {y} <= {y} + {src(5)};")
    def p_iface():
        it, u, y = new("if_"), new("u"), new("y"); m = new("cons"); out(y, 8)
        mods.append(f"interface {it}_{n} #(parameter W = 8)(input logic clk); logic v, r; logic [W-1:0] x; function automatic logic go(); return v && r; endfunction modport m(output v, x, input r); modport s(input v, x, clk, output r, import go); endinterface")
        mods.append(f"module {m}_{n}({it}_{n}.s p, input logic st, output logic [7:0] y); assign p.r = {r.choice(['!st', 'st', 'st ^ y[0]'])}; always_ff @(posedge p.clk) if ({r.choice(['p.v && p.r', 'p.v'])}) y <= {r.choice(['p.x', 'y + p.x', '{y[6:0], ^p.x}'])}; endmodule")
        body.append(f"  {it}_{n} {u}(.clk(clk)); assign {u}.v = {bit()}; {r.choice(['assign', 'always_comb'])} {u}.x = {src(8)}; {m}_{n} {u}_c(.p({u}), .st({bit()}), .y({y}));")
    def p_comb():
        y, z, t = new("y"), new("z"), new("t"); out(y, 8); out(z, 3); body.append(f"  logic [7:0] {t}; always_comb begin {t} = {src(8)}; {z} = '0; for (int i = 0; i < 8; i {r.choice(['+= 2','++'])}) begin if ({t}[i]) {z}++; else {t}[7-i] = {bit()}; end {y} = {t}; if ({z} > {r.randrange(5)}) {y}[{src(3)}] = 1'b{r.randrange(2)}; {{{y}[7], {y}[0]}} = {{{y}[0], {bit()}}}; end")
    def p_casez():
        y = new("y"); w = r.choice([4, 9]); out(y, w); pats = ["".join(r.choice("01??") for _ in range(6)) for _ in range(r.choice([3, 5]))]; h = r.choice(["casez", "priority casez", "casex"])
        body.append(r.choice(["  always_comb", "  always_ff @(posedge clk)"]) + f" begin {h} ({src(6)}) " + " ".join(f"6'b{p}: {y} {{A}} {src(w)};" for p in pats) + f" default: {y} {{A}} {src(w)}; endcase end")
        body[-1] = body[-1].replace("{A}", "<=" if "_ff" in body[-1] else "=")
    def p_param():
        T, y = new("LT"), new("y"); out(y, 8); N = 8; w = 8
        body.append(f"  localparam logic [7:0] {T} [0:{N-1}] = '{{{', '.join(f'8{chr(39)}h{r.getrandbits(8):02x}' for _ in range(N))}}}; localparam int {T}S = {r.choice([f'$clog2({r.randrange(5,99)})', f'({r.randrange(9)} > 4) ? 3 : 2', '$bits(d)/8'])}; {r.choice(['assign ' + y + ' = ', 'always_ff @(posedge clk) ' + y + ' <= '])}{T}[{src(3)}] >> ({T}S - 2);")
    def p_stream():
        y = new("y"); out(y, 16); body.append(f"  assign {y} = {r.choice([f'{{<<{{{src(16)}}}}}', f'{{<<4{{{src(16)}}}}}', f'{{<<byte{{{src(8)}, {src(8)}}}}}', f'{{>>{{{src(4)}, {src(12)}}}}}'])};")
    def p_split():
        y, w = new("y"), 8; out(y, w); body.append(f"  assign {y}[3:0] = {src(4)}; assign {{{y}[4], {y}[7:5]}} = {src(4)} {r.choice('+-')} {src(4)};")
    def p_arrport():
        m, y = new("ap"), new("y"); out(y, 6); N = r.choice([2, 3]); mods.append(f"module {m}_{n}(input logic clk, input logic [5:0] x [{N}], output logic [5:0] y [{N}]); always_ff @(posedge clk) for (int i = 0; i < {N}; i++) y[i] <= x[({N-1}-i)] {r.choice('+^-')} (i == 0 ? y[{N-1}] : x[i-1]); endmodule")
        body.append(f"  logic [5:0] {m}i [{N}], {m}o [{N}]; assign {m}i = '{{{', '.join(src(6) for _ in range(N))}}}; {m}_{n} {m}u(.clk(clk), .x({m}i), .y({m}o)); assign {y} = {m}o[{r.randrange(N)}] ^ {m}o[{r.randrange(N)}];")
    def p_ar():
        y = new("y"); out(y, 8); e = r.choice(["posedge rst", "negedge rst_n"]); c = "rst" if "pos" in e else "!rst_n"
        body.append(f"  always_ff @(posedge {r.choice(['clk','ck2'])} or {e}) if ({c}) {y} <= {r.choice(['0', '8'+chr(39)+'h5a', chr(39)+'1'])}; else if ({bit()}) begin {y} <= {src(8)}; if ({bit()}) {y}[{r.randrange(4)} +: 4] <= {src(4)}; end else {y} <= {y} {r.choice(['+ 1', '<< 1', '^ ' + src(8)])};")
    P = [p_struct, p_union, p_enum, p_func, p_task, p_inside, p_mem, p_mem, p_md, p_gen, p_arith, p_arith, p_latch, p_gate, p_div, p_iface, p_comb, p_casez, p_param, p_stream, p_split, p_arrport, p_ar]
    for _ in range(r.choice([3, 4, 6, 8])):
        r.choice(P)()
        for name, w, s in later:
            if w == 1: bits.append(f"{name}[0]")
            elif s: sgn[name] = w
            else: pool[name] = w
        later.clear()
    ck = r.choice(["ck2=6@1", "ck2=4", "ck2=2", "ck2=10@3"])
    head = [f"  input logic clk, ck2, rst, rst_n, e, f, g", "  input logic [7:0] a, b", "  input logic [15:0] c", "  input logic [31:0] d", "  input logic signed [7:0] s", "  input logic signed [15:0] t"]
    if not any("ck2" in x for x in body): ck = ""
    return f"//C clk=2{',' + ck if ck else ''} rst rst_n\n" + "\n".join(f"package pk_{n}; {' '.join(pk)} endpackage" for _ in (1,) if pk) + "\n" + "\n".join(mods) + f"\nmodule {n}" + (f" import pk_{n}::*;" if pk else "") + "(\n" + ",\n".join(head + decl) + "\n);\n" + "\n".join(body) + "\nendmodule\n"
if __name__ == "__main__":
    import sys; print(make(f"case_{sys.argv[1]}", random.Random(f"gq{sys.argv[1]}")))
