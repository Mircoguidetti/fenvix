"""Blocks in the style of real chips, glued at random: interfaces with clocks and tasks, hierarchical names, package variables, generate with an edge for each lane, functions with side effects, memories on two clocks, latches.
Every block: f(c) -> lines; it adds to c.words (8 bits), c.bits, c.clocks, c.resets."""


class C:
    def __init__(s, name, r):
        s.r, s.name, s.n = r, name, 0
        s.words, s.bits, s.resets, s.top, s.mods, s.out = ["a", "b"], ["en", "f"], ["rst_n", "rst_n"], [], [], []
        k = r.random(); s.cks = ["clk"] if k < .35 else ["clk", "ck"]
        s.per = {"clk": r.choice(["2@0", "2@0", "4@0", "4@1"]), "ck": r.choice(["2@0", "6@1", "6@2", "4@1", "10@3"])}
        s.clocks = [*s.cks]
        s.soft = r.random() < .5     # only tame clocks

    def id(s, k="x"): s.n += 1; return f"{k}{s.n}"
    def p(s, *x): return s.r.choice(x)
    def b(s):
        r = s.r; k = r.random()
        if k < .5: return r.choice(s.bits)
        if k < .75: return f"{r.choice(s.words)}[{r.randrange(8)}]"
        if k < .9: return f"({r.choice(s.bits)} {r.choice('&|^')} {r.choice(s.words)}[{r.randrange(8)}])"
        return f"!{r.choice(s.bits)}"
    def w(s, own=None):
        r = s.r; k = r.random(); x = own if own and r.random() < .4 else r.choice(s.words)
        if k < .35: return x
        if k < .8: return f"({x} {r.choice(['+', '-', '^', '&', '|'])} {r.choice([*s.words, chr(39).join(('8', 'd' + str(r.randrange(256))))])})"
        if k < .9: return f"({s.b()} ? {x} : {r.choice(s.words)})"
        return f"{{{x}[{r.randrange(4)}:0], {r.choice(s.words)}[7:{4}]}}"
    def e(s): return s.p("posedge", "posedge", "posedge", "negedge")
    def ck(s): return s.r.choice(s.clocks)
    def rs(s): return s.r.choice(s.resets)
    def w2(s, n=2): return f"{n}'({s.w()})"
    def k8(s): return f"8'd{s.r.randrange(256)}"
    def edge(s, reset=.4):
        """(event list, reset test or None)"""
        if s.r.random() < reset: x = s.rs(); return f"{s.e()} {s.ck()} or negedge {x}", f"!{x}"
        return f"{s.e()} {s.ck()}", None


def intf(c):
    """an interface that carries its clock, a register and a task; two modules on it"""
    r, i = c.r, c.id("I"); u = i.lower(); op = c.p("<=", "<=", "="); L = []
    fun = r.random() < .6; static = c.p("", "automatic ")
    c.mods.append(f"""interface {i} #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m{', import push, import look' if fun else ''}); modport t(input q, p, output v, d);
  task {static}push(input logic [7:0] x); m[p] {op} x; p {op} p + K[1:0]; endtask
  function {static}logic [7:0] look(input logic [1:0] y); look = m[y] ^ {{6'd0, p}}; endfunction
endinterface""")
    ck, rst = c.edge(1); e1 = c.p("posedge", "posedge", "negedge")
    c.mods.append(f"""module {i}_s({i}.s z, input logic e, output logic [7:0] y);
  always_ff @({e1} z.ck or negedge z.rn) if (!z.rn) begin z.q <= {c.k8()}; z.p {op} 0; {'for (int j = 0; j < 4; j++) z.m[j] ' + op + ' 8' + chr(39) + 'd3;' if r.random() < .5 else ''} end
    else begin if (z.v & e) {'z.push(z.d);' if fun else f'begin z.m[z.p] {op} z.d; z.p {op} z.p + 1; end'} z.q <= z.d + {c.p('z.q', '{6' + chr(39) + 'd0, z.p}', 'z.m[z.p]', 'z.m[1]')}; end
  assign y = {'z.look(z.d[1:0])' if fun and r.random() < .5 else c.p('z.m[z.p]', 'z.m[z.d[1:0]]', 'z.q ^ z.m[2]')};
endmodule""")
    n = c.p(0, 0, 2, 3); y = f"{u}_y"; g = c.ck()
    if not n:
        L += [f"wire [7:0] {y}; {i} #({r.randrange(1, 4)}) {u}(.ck({g}), .rn({c.rs()})); {i}_s {u}_m(.z({u}), .e({c.b()}), .y({y}));", f"assign {u}.v = {c.b()}; assign {u}.d = {c.w()};"]
        c.words += [y, f"{u}.q"]; c.bits.append(f"{u}.p[0]")
        if r.random() < .3: c.words.append(f"{u}_m.y")
    else:
        L += [f"wire [7:0] {y} [0:{n - 1}]; {i} #({r.randrange(1, 4)}) {u}[0:{n - 1}](.ck({g}), .rn({c.rs()}));",
              f"for (genvar g = 0; g < {n}; g++) begin : {u}_g {i}_s m(.z({u}[g]), .e({c.b()}), .y({y}[g])); assign {u}[g].v = {c.b()}; " + (f"assign {u}[g].d = {c.w()} + 8'(g); " if r.random() < .5 else f"always_ff @({c.e()} {c.ck()}) {u}[g].d <= {c.w()} + 8'(g); ") + "end"]
        c.words += [f"{y}[{k}]" for k in range(n)] + [f"{u}[{n - 1}].q"]
        if r.random() < .5: c.words.append(f"{u}_g[1].m.y")
    c.top += L


def hier(c):
    """a module whose registers other ones read and write by their hierarchical names"""
    r, m = c.r, c.id("H"); u = m.lower(); op = c.p("<=", "="); ev, rst = c.edge(.5)
    e = c.p("posedge", "negedge")
    c.mods.append(f"""module {m} #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st{c.p('', ' = 5')}; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg{c.p('', ' = 8' + chr(39) + 'h11')};
  always_ff @({e} ck{' or negedge rn' if r.random() < .5 else ''}) if (!rn) st <= S; else begin st <= {c.p('st + d', 'd ^ cfg', 'mem[d[1:0]] + 1')}; {c.p('mem[st[1:0]] ' + op + ' d;', 'mem[S & 3] ' + op + ' st;', '')} end
  {c.p('always_latch if (!ck) hold = d[0];', 'always_ff @(negedge ck) hold <= d[1];', 'assign hold = d[2] & rn;')}
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {{7'd0, hold}}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule""")
    s1, s2 = r.choice([1, 2, 3]), r.choice([1, 2, 3]); k1 = c.ck(); q = f"{u}_q"
    c.top += [f"wire [7:0] {q}0, {q}1; {m} #({s1}) {u}0(.ck({k1}), .rn({c.rs()}), .d({c.w()}), .q({q}0)); {m} #({s2}) {u}1(.ck({c.p(k1, c.ck())}), .rn({c.rs()}), .d({c.w()}), .q({q}1));"]
    c.words += [f"{q}0", f"{q}1", f"{u}0.st", f"{u}1.{'bg' if s2 > 1 else 'sm'}.x", f"{u}0.mem[{r.randrange(4)}]"]; c.bits.append(f"{u}1.hold")
    if r.random() < .5: c.clocks.append(f"{u}0.st[0]") if not c.soft else None
    if r.random() < .6: c.top.append(f"always_ff @({c.e()} {c.ck()}) if ({c.b()}) {u}0.cfg <= {c.w()};")
    if r.random() < .4: c.top.append(f"always_ff @({c.e()} {c.ck()}) if ({c.b()}) {u}1.cfg {c.p('<=', '=')} {u}0.cfg + {u}1.st;")
    else: c.top.append(f"always_comb {u}1.cfg = {c.w()};" if r.random() < .3 else "")


def pack(c):
    """a package with variables that processes of two modules change through its tasks"""
    r, p = c.r, c.id("P"); u = p.lower(); op = c.p("=", "<=", "<=", "<=")
    c.mods.append(f"""package {p};
  typedef enum logic [1:0] {{A{u} = {r.randrange(2)}, B{u} = 2, C{u} = 3}} t{u}; typedef struct packed {{t{u} k; logic [5:0] n;}} s{u};
  s{u} cur{c.p('', ' = 8' + chr(39) + 'h42')}; int cnt{c.p('', ' = 7')}; logic [7:0] log [0:3];
  function {c.p('', 'automatic ')}logic [7:0] f{u}(input logic [7:0] x, input logic [7:0] y = 8'd9); {c.p('return x + y;', 'f' + u + ' = x ^ y; if (x[0]) return y; f' + u + ' += 3;', 'case (x[1:0]) 0: return x; 1: return y; default: return x - y; endcase')} endfunction
  task {c.p('', 'automatic ')}t{u}_put(input logic [7:0] x); log[cnt[1:0]] <= x; cnt {op} cnt + 1; cur.n {op} cur.n + x[5:0]; endtask
endpackage""")
    e, rst = c.edge(.5)
    clear = f"if ({rst}) begin {p}::cnt {op} 0; {p}::cur {op} '{{{p}::B{u}, 6'd4}}; end else " if rst else ""
    c.top += [f"always_ff @({e}) {clear}if ({c.b()}) {p}::t{u}_put({p}::f{u}({c.w()}));", f"logic [7:0] {u}_o; always_ff @({c.e()} {c.ck()}) {u}_o <= {p}::f{u}({p}::log[{c.w2()}], {c.w()}) + {p}::cur;",
              f"wire [7:0] {u}_c = {p}::cur ^ {p}::cnt[7:0];", f"wire [7:0] {u}_f = {p}::f{u}(.y({c.w()}), .x({c.w()}));"]
    c.words += [f"{u}_o", f"{u}_c", f"{u}_f"]


def lanes(c):
    """a generate with a process for each lane, with an edge, a reset and a clock of its own"""
    r, g = c.r, c.id("g"); n = c.p(2, 3, 4); q = f"{g}_q"; ks = [c.ck() for _ in range(n)]; typ = c.p(f"logic [{n - 1}:0][7:0] {q}", f"logic [7:0] {q} [0:{n - 1}]", f"logic [0:{n - 1}][7:0] {q}")
    c.top += [f"{typ}; wire [{n - 1}:0] {g}_k = {{{', '.join(ks)}}};" if r.random() < .5 and not c.soft else f"{typ};"]
    vec = "_k = " in c.top[-1]; ck = f"{g}_k[g]" if vec else ks[0]; rs = c.rs(); prev = c.p(f"{q}[(g + {n - 1}) % {n}]", f"(g > 0 ? {q}[(g + {n - 1}) % {n}] : {c.w()})", c.w())
    c.top += [f"for (genvar g = 0; g < {n}; g++) begin : {g} logic [7:0] t; if (g[0] == {r.randrange(2)}) begin : e always_ff @(posedge {ck} or negedge {rs}) if (!{rs}) {q}[g] <= 8'(g * 7); else if ({c.b()}) {q}[g] <= {prev} + t; end\n"
              f"  else begin : o always_ff @({c.p('negedge', 'posedge')} {c.ck() if r.random() < .4 else ck}) {q}[g] <= {prev} ^ t; end\n  " + c.p(f"always_comb t = {c.w()} + 8'(g);", f"always_latch if ({ck} ^ g[0]) t = {c.w()};", f"assign t = {q}[g] >> 1;") + " end"]
    c.words += [f"{q}[{k}]" for k in range(n)] + [f"{g}[{n - 1}].t"]


def cells(c):
    """clock cells in modules: gates, dividers, muxes, inverters, on the clocks that there are; and reset synchronizers"""
    r, m = c.r, c.id("K"); u = m.lower(); k = r.randrange(7); ck = c.ck()
    if k == 0: c.mods.append(f"module {m}(input ck, input e, input te, output g); logic l; always_latch if (!ck) l = e | te; assign g = ck & l; endmodule"); c.top.append(f"wire {u}; {m} {u}_i(.ck({ck}), .e({c.b()}), .te({c.p(c.b(), chr(49) + chr(39) + 'b0')}), .g({u}));"); c.clocks.append(u)
    elif k == 1: rs = c.rs(); c.mods.append(f"module {m} #(parameter N = 3)(input ck, input rn, output logic g); logic [1:0] n; always_ff @(posedge ck or negedge rn) if (!rn) begin n <= 0; g <= 0; end else if (n == N - 1) begin n <= 0; g <= ~g; end else n <= n + 1; endmodule"); c.top.append(f"wire {u}; {m} #({r.randrange(1, 4)}) {u}_i(.ck({ck}), .rn({rs}), .g({u}));"); c.clocks.append(u); c.bits.append(u)
    elif k == 2 and not c.soft: c.top.append(f"wire {u} = {c.b()} ? {ck} : {c.ck()};"); c.clocks.append(u)
    elif k == 3: c.top.append(f"function automatic logic {u}_f(input logic x, input logic y); return {c.p('x & y', 'y ? x : 1' + chr(39) + 'b0', '~x', '~(x & y)')}; endfunction logic {u}_l; always_latch if (!{ck}) {u}_l = {c.b()}; wire {u} = {u}_f({ck}, {u}_l);"); c.clocks.append(u)
    elif k == 4: c.mods.append(f"module {m} #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {{s[D-2:0], 1'b1}}; assign rn = s[D-1]; endmodule"); c.top.append(f"wire {u}; {m} #({c.p(2, 3)}) {u}_i(.ck({ck}), .an({c.rs()}), .rn({u}));"); c.resets.append(u); c.bits.append(u)
    elif k == 5: c.top.append(f"struct packed {{logic c; logic r; logic [5:0] x;}} {u}; assign {u}.c = {c.p('', '~')}{ck}; assign {u}.r = {c.rs()}; assign {u}.x = {c.w2(6)};"); c.clocks.append(f"{u}.c"); c.resets.append(f"{u}.r"); c.words.append(u) if r.random() < .2 else None
    else: c.mods.append(f"module {m}(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {{q, g2, g1}} <= 0; else {{q, g2, g1}} <= {{g2, g1, n ^ (n >> 1)}}; endmodule"); c.top.append(f"wire [7:0] {u}; {m} {u}_i({ck}, {c.ck()}, {c.rs()}, {c.w()}, {u});"); c.words.append(u)


def func(c):
    """functions and tasks of the module that change its variables, called from several kinds of places"""
    r, f = c.r, c.id("f"); st = c.p("", "automatic ", "static "); op = c.p("=", "<=", "<=", "<="); e, rst = c.edge(.5)
    c.top += [f"logic [7:0] {f}_n, {f}_h, {f}_o; logic [7:0] {f}_v [0:3];",
              f"function {st}logic [7:0] {f}_add(input logic [7:0] x, output logic [7:0] was); was = {f}_n; {f}_n = {f}_n + x; {c.p(f'return {f}_n ^ was;', f'if (x[7]) return was; {f}_add = {f}_n;' if st == 'automatic ' else f'{f}_add = {f}_n + 1;')} endfunction",
              f"task {st}{f}_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); {f}_v[i] <= x; if (x[0]) {f}_v[i ^ 2'd1] <= z; z = z + x; endtask"]
    clear = f"if ({rst}) begin {f}_n = {c.k8()}; {f}_o <= 0; {'foreach (' + f + '_v[i]) ' + f + '_v[i] <=' + ' 8' + chr(39) + '(i);' if r.random() < .6 else ''} end else " if rst else ""
    c.top += [f"always @({e}) {clear}begin : {f}_b logic [7:0] w, t; w = {c.w()}; t = {f}_add({c.w()}, w); {c.p(f'if ({c.b()}) ', '')}{f}_put(2'({c.p('t', 'w', 'b')}), t, w); {f}_o <= w + t; {c.p(f'if ({c.b()}) void' + chr(39) + f'({f}_add(1, w));', '')} end",
              f"always_ff @({c.e()} {c.ck()}) {f}_h <= {c.p(f'{f}_v[{c.w2()}]', f'{f}_n + {f}_h', f'{f}_o ^ {f}_v[2]')};"]
    c.words += [f"{f}_n", f"{f}_h", f"{f}_o", f"{f}_v[{r.randrange(4)}]"]


def mem(c):
    """a memory in a module, with ports on two clocks, byte enables, a first content, a read with or without a register"""
    r, m = c.r, c.id("M"); u = m.lower(); D = c.p(4, 6, 8, 16); A = {4: 2, 6: 3, 8: 3, 16: 4}[D]; k1, k2 = c.ck(), c.ck(); two = r.random() < .5; init = c.p("", f"initial for (int i = 0; i < {D}; i++) m[i] = 16'(i * {r.randrange(1, 9999)});", f"initial begin m = '{{default: 16'h{r.getrandbits(16):x}}}; m[1] = 3; end")
    wr = c.p("for (int i = 0; i < 2; i++) if (be[i]) m[wa][i*8 +: 8] <= wd[i*8 +: 8];", "if (be[0]) m[wa] <= wd;", "if (be[1]) m[wa][15:8] <= wd[15:8]; if (be[0]) m[wa][7:0] <= wd[7:0];", "if (|be) m[wa][wd[1:0]*4 +: 4] <= wd[3:0];")
    rd = c.p("assign rd = m[ra];", f"always_ff @({c.p('posedge', 'negedge')} rk) if (re) rd <= m[ra];", "logic [A-1:0] r_; always_ff @(posedge rk) r_ <= ra; assign rd = m[r_];", "always_latch if (!rk) rd = m[ra];", "always_ff @(posedge rk) rd <= (we && wa == ra) ? wd : m[ra];")
    c.mods.append(f"""module {m} #(parameter A = {A}, D = {D})(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [{c.p('0:D-1', 'D-1:0', '0:D-1')}]; {init}
  always_ff @(posedge wk) if (we) begin {wr} end
  {f"always @({c.p('posedge', 'negedge')} rk) if (re && ra != wa) m[ra] <= wd ^ m[wa];" if two else ''}
  {rd} assign pk = m[{r.randrange(D)}];
endmodule""")
    c.top += [f"wire [15:0] {u}, {u}_p; {m} {u}_i(.wk({k1}), .rk({k2}), .we({c.b()}), .re({c.b()}), .be({{{c.b()}, {c.b()}}}), .wa({c.w()}), .ra({c.w()}), .wd({{{c.w()}, {c.w()}}}), .rd({u}), .pk({u}_p));"]
    c.words += [f"{u}[7:0]", f"{u}[15:8]", f"{u}_p[7:0]"]
    c.words = [x for x in c.words if "[7:0]" not in x and "[15:8]" not in x]; c.top.append(f"wire [7:0] {u}_l = {u}[7:0], {u}_h = {u}[15:8], {u}_k = {u}_p[7:0] ^ {u}_p[15:8];"); c.words += [f"{u}_l", f"{u}_h", f"{u}_k"]


def rows(c):
    """a table of rows, one process for each, at columns that move inside of a row (new code: Runner.reach and Runner.outside)"""
    r, t = c.r, c.id("t"); R_, K = c.p(2, 3, 4), c.p(2, 3, 4); kind = r.random(); decl = c.p(f"logic [{R_-1}:0][{K-1}:0][3:0] {t}", f"logic [3:0] {t} [0:{R_-1}][0:{K-1}]", f"logic [{K-1}:0][3:0] {t} [0:{R_-1}]", f"logic [0:{R_-1}][0:{K-1}][3:0] {t}")
    j = c.id("j"); c.top.append(f"{decl}; wire [{1 if K < 3 else 2}:0] {j} = {c.w()};"); guard = c.p("", f"if ({j} < {K}) ", f"if ({j} <= {K - 1}) ", f"if ({j} < {K} && {c.b()}) ")
    how = c.p("ff", "ff", "comb", "latch"); val = f"4'({c.w()})"
    for g in range(R_):
        x = f"{t}[{g}][{j}{c.p('', '', '[0]')}]{c.p('', '', '[1:0]')}"; val = f"4'({c.w()})"
        if how == "ff": e, rst = c.edge(.4); pre = f"if ({rst}) for (int i = 0; i < {K}; i++) {t}[{g}][i] <= 4'(i); else " if rst else ""; c.top.append(f"always_ff @({e}) {pre}{guard}{x} <= {val};")
        elif how == "comb": c.top.append(f"always_comb begin for (int i = 0; i < {K}; i++) {t}[{g}][i] = 4'(i + {g}); {guard}{x} = {val}; end")
        else: c.top.append(f"always_latch if ({c.b()}) {guard}{x} = {val};")
    o = c.id("w"); c.top.append(f"wire [7:0] {o} = {{{t}[{c.r.randrange(R_)}][{c.r.randrange(K)}], {t}[{c.r.randrange(R_)}][{c.r.randrange(K)}]}};"); o2 = c.id("w"); c.top.append(f"wire [7:0] {o2} = {{4'd0, {t}[{c.p(0, 1)}][{c.b()}]}};"); c.words += [o, o2]


def lat(c):
    """latches of two phases, latch arrays, with a reset"""
    r, l = c.r, c.id("l"); k = c.ck(); q = r.randrange(4)
    if q == 0: c.top.append(f"logic [7:0] {l}a, {l}b; always_latch if ({k}) {l}a = {c.w()}; always_latch if (!{k}) {l}b = {l}a + 1;"); c.words += [f"{l}a", f"{l}b"]
    elif q == 1: c.top.append(f"logic [7:0] {l}m [0:3]; for (genvar g = 0; g < 4; g++) begin : {l}g logic e; always_latch if (!{k}) e = {c.b()} && {c.w2()} == g; always_latch if ({k} & e) {l}m[g] = {c.w()}; end wire [7:0] {l}o = {l}m[{c.w2()}];"); c.words += [f"{l}o", f"{l}m[1]"]
    elif q == 2: x = c.rs(); c.top.append(f"logic [7:0] {l}a; always_latch if (!{x}) {l}a = {c.k8()}; else if ({c.p(k, '!' + k, c.b())}) {l}a = {c.w()};"); c.words.append(f"{l}a")
    else: c.mods.append(f"module L{l} #(parameter W = 8, parameter type T = logic [W-1:0])(input g, input T d, output T q, output T nq); always_latch if (g) q <= d; assign nq = ~q; endmodule"); c.top.append(f"wire [7:0] {l}a, {l}b; L{l} #(.T(logic [7:0])) {l}_i({c.p(k, '~' + k, c.b())}, {c.w()}, {l}a, {l}b);"); c.words += [f"{l}a", f"{l}b"]


def reg(c):
    """registers with set and reset, iff, a first value"""
    r, q = c.r, c.id("q"); e, rst = c.edge(.6); first = c.p("", "", f" = {c.k8()}"); two = c.rs()
    if rst and r.random() < .3 and two not in rst: c.top.append(f"logic [7:0] {q}{first}; always_ff @({e} or negedge {two}) if ({rst}) {q} <= {c.k8()}; else if (!{two}) {q} <= {c.k8()}; else {q} <= {c.w(q)};")
    elif rst: c.top.append(f"logic [7:0] {q}{first}; always_ff @({e}) if ({rst}) {q} <= {c.k8()}; else {c.p('', f'if ({c.b()}) ')}{q} <= {c.w(q)};")
    else: c.top.append(f"logic [7:0] {q}{first}; always_ff @({e}{c.p('', '', ' iff ' + c.b())}) {c.p('', f'if ({c.b()}) ')}{q} <= {c.w(q)};")
    c.words.append(q)


ALL = [intf, hier, pack, lanes, cells, cells, func, mem, rows, lat, reg]


def make(name, r, pool=ALL, few=(2, 4)):
    c = C(name, r); n = r.randint(*few)
    for f in r.choices(pool, k=n): f(c)
    reg(c)
    outs = [w for w in c.words if w not in ("a", "b")]; bits = [x for x in c.bits if x not in ("en", "f")]
    r.shuffle(outs); outs = outs[:14]
    head = f"//C {','.join(f'{k}={c.per[k]}' for k in c.cks)} rst_n\n"
    return head + "\n".join(c.mods) + f"\nmodule {name}({''.join(f'input {k}, ' for k in c.cks)}input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [{8 * len(outs) - 1}:0] o, output [{len(bits)}:0] p);\n" + "\n".join(c.top) + f"\nassign o = {{{', '.join(outs)}}}; assign p = {{1'b0{''.join(', ' + b for b in bits)}}};\nendmodule\n"
