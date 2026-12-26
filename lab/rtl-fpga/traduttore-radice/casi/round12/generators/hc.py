"""Small circuits: events written in ways that the other generators leave out (a function call, an element chosen by a wire, a name inside of another block or module, `edge`, two clocks in a list), clocks that go through primitives, ports of arrays, static variables, named blocks; everything read by everything."""


def make(name, r):
    P = lambda *x: r.choice(x)
    two = r.random() < .7; per = {"clk": P("2@0", "4@0", "4@1"), "ck": P("2@0", "6@1", "6@2", "10@3", "4@0")}; ins = ["clk", "ck"] if two else ["clk"]
    bits = ["en", "f"]; words = ["a"]; cks = [*ins]; mods = []; L = []; n = [0]
    def id(k): n[0] += 1; return f"{k}{n[0]}"
    def b(): return P(P(*bits), P(*bits), f"{P(*words)}[{r.randrange(4)}]", f"({P(*bits)} {P('&', '|', '^')} {P(*bits)})", f"!{P(*bits)}")
    def w(): return P(P(*words), f"({P(*words)} {P('+', '-', '^', '&')} {P(*words)})", f"({b()} ? {P(*words)} : 4'd{r.randrange(16)})", f"({P(*words)} + 4'd1)")
    def ev(reads=True):
        """something that starts a process"""
        c, e = P(*cks), P("posedge", "posedge", "negedge"); k = r.randrange(9)
        if k < 3: return f"{e} {c}"
        if k == 3: g = id("fk"); L.append(f"function automatic logic {g}(input logic x, input logic y); {P('return x & ~y;', g + ' = x; if (y) ' + g + ' = 0;', 'case ({x, y}) 2' + chr(39) + 'b10: return 1; default: return 0; endcase')} endfunction"); return f"{e} {g}({c}, {P(*bits)})"
        if k == 4: v = id("cv"); L.append(f"wire [3:0] {v} = {{{P(*cks)}, {c}, {b()}, ~{c}}};"); return f"{e} {v}[{P('2', '0', '3', '{1' + chr(39) + 'b1, ' + P(*bits) + '}')}]"
        if k == 5: return f"{e} {c} iff {b()}"
        if k == 6: return f"edge {c}"
        if k == 7: return f"{e} {c} or {P('posedge', 'negedge')} {P(*cks)}"
        return f"{e} ({P(*bits)} ? {c} : {P(*cks)})"
    for _ in range(r.randint(3, 6)):
        k = r.randrange(15); q = id("q"); op = P("<=", "<=", "<=", "=")
        if k <= 2: E = ev(); L.append(f"logic [3:0] {q}{P('', ' = 4' + chr(39) + 'd6')}; always @({E}) {P('', f'if ({b()}) ')}{q} {op} {w()};"); words.append(q)
        elif k == 3: E = ev(); x = P("rn", "rn", *bits); L.append(f"logic [3:0] {q}; always_ff @({E.split(' iff')[0]} or negedge {x}) if (!{x}) {q} <= {P('0', '4' + chr(39) + 'd9', 'a')}; else {q} <= {w()};"); words.append(q)
        elif k == 4: E = ev(); L.append(f"logic {q}{P('', ' = 1')}; always @({E}) {P('', f'if ({b()}) ')}{q} {op} {P('~' + q, b(), q + ' ^ ' + b())};"); bits.append(q); cks.append(q) if r.random() < .6 else None
        elif k == 5: m = id("cell"); mods.append(f"module {m}(input i, input e, output o, output on); {P('and (o, i, e); not (on, i);', 'wire t; bufif1 (t, i, e); bufif0 (t, 1' + chr(39) + 'b0, e); assign o = t; assign on = ~t;', 'logic l; always_latch if (!i) l <= e; assign o = i & l; assign on = l;', 'assign {o, on} = e ? {i, ~i} : 2' + chr(39) + 'b01;', 'logic d; always_ff @(posedge i) d <= ~d & e; assign o = d; assign on = ~d;')} endmodule"); L.append(f"wire {q}, {q}n; {m} {q}_i({P(*cks)}, {b()}, {q}, {q}n);"); cks += [q] + ([f"{q}n"] if r.random() < .4 else []); bits.append(q)
        elif k == 6: L.append(f"logic [3:0] {q}; always_latch if ({P(*cks, b())}) {q} = {w()};"); words.append(q)
        elif k == 7: L.append(f"logic {q}; always_latch if ({P('', '!')}{P(*cks)}) {q} = {b()};"); bits.append(q); cks.append(f"({P(*cks)} & {q})") if r.random() < .5 else None
        elif k == 8: B = id("blk"); E = ev(); L.append(f"always @({E}) begin : {B} {P('static ', '')}logic [3:0] t{P('', ' = 3')}; {P('', 'static int k; k = k + 1; ')}t {P('=', '=', '<=')} {w()} + t; end"); words.append(f"{B}.t")
        elif k == 9: m = id("arr"); N = P(2, 3); mods.append(f"module {m}(input c, input rn, input d, output logic q); {P('always_ff @(posedge c or negedge rn) if (!rn) q <= 0; else q <= d;', 'always @(posedge c) q <= d; logic fr; always @* if (!rn) fr = 1; else fr = q;', 'always_ff @(negedge c) q <= d ^ rn;')} endmodule"); x = P(*cks); L.append(f"wire [{N}:0] {q}; assign {q}[0] = {b()}; {m} {q}_i[{N-1}:0](.c({P(x, x, '{' + ', '.join(P(*cks) for _ in range(N)) + '}')}), .rn(rn), .d({q}[{N-1}:0]), .q({q}[{N}:1]));"); bits += [f"{q}[{N}]", f"{q}_i[0].q"]
        elif k == 10: E = ev(); g = id("fs"); L.append(f"logic [3:0] {q}; function {P('static ', '')}logic [3:0] {g}(input logic [3:0] x); logic [3:0] s; s = s + x; {g} = s ^ {P(*words)}; endfunction always @({E}) {q} {op} {g}({w()});"); words.append(q)
        elif k == 11: E = ev(); L.append(f"logic [3:0] {q} [0:1][0:1]; always @({E}) begin {P(f'{q}[{b()}][{b()}] <= {w()};', f'{q}[{b()}] <= {q}[{b()}];', f'{q}[0][{b()}] <= {w()}; {q}[1] <= {q}[0];')} end"); words += [f"{q}[0][1]", f"{q}[1][{P(*bits)}]"]
        elif k == 12: L.append(f"wire [3:0] {q}; assign {q}[1:0] = {w()}; assign {q}[3:2] = {{{P(*cks)}, {b()}}};"); words.append(q); bits.append(f"{q}[3]")
        elif k == 13: E = ev(); T = id("tk"); L.append(f"logic [3:0] {q}, {q}b; task {P('automatic ', '')}{T}(input logic [3:0] x, output logic [3:0] y); y = x + {q}; {q} {op} {P(f'{q} + 1', 'x')}; endtask always @({E}) begin {T}({w()}, {q}b); {P('', f'if ({b()}) {T}({q}b, {q}b);')} end"); words += [q, f"{q}b"]
        else: E = ev(); L.append(f"struct packed {{logic c; logic [2:0] n;}} {q}; always @({E}) begin {q}.n {op} {q}.n + 3'd1; {P('', f'if ({b()}) ')}{q}.c {op} {q}.n[{r.randrange(3)}]; end"); words.append(q); cks.append(f"{q}.c") if r.random() < .5 else bits.append(f"{q}.c")
    outs = [x for x in words if x != "a"]; bs = [x for x in bits if x not in ("en", "f")]
    return f"//C {','.join(f'{k}={per[k]}' for k in ins)} rn\n" + "\n".join(mods) + f"\nmodule {name}({''.join(f'input {k}, ' for k in ins)}input rn, input en, input f, input [3:0] a, output [{4 * max(len(outs), 1) - 1}:0] o, output [{len(bs)}:0] p);\n" + "\n".join(L) + f"\nassign o = {{{', '.join(outs) or 'a'}}}; assign p = {{1'b0{''.join(', ' + x for x in bs)}}};\nendmodule\n"
