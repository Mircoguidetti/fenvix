"""Pieces of real chips on two clocks (dual edge outputs, odd dividers, clock switches without glitches, pulse and bus synchronizers, SPI and JTAG on both edges), and forms with side effects that the other generators leave out
(tasks of another module, class with static variables, `bind`, `.*` and ports with a default, assignments inside of expressions, ++ in a position, foreach on some dimensions, nested modules). Each one: f(c, i) -> output of 8 bits."""
import hb
NOLAT = False


def callin(c, i):
    op = c.p("<=", "<=", "=")
    c.mods.append(f"""module Mc{i}(input ck, input rn, output logic [7:0] s); logic [7:0] n; logic [7:0] t [0:1];
  task {c.p('', 'automatic ')}hit(input logic [7:0] x, input logic k); t[k] <= x; if (x[7]) n {op} n + x; endtask
  function {c.p('', 'automatic ')}logic [7:0] peek(input logic k); return t[k] ^ n; endfunction
  {c.p('always_ff @(posedge ck) s <= peek(n[0]);', 'assign s = t[0] + n;', 'always_comb s = t[n[0]];')} endmodule""")
    k = c.ck(); c.top.append(f"wire [7:0] mc{i}; Mc{i} mi{i}(.ck({c.p(k, c.ck())}), .rn(rst_n), .s(mc{i})); always @({c.e()} {k}) begin if ({c.b()}) mi{i}.hit({c.w()}, {c.b()}); {c.p('', f'if ({c.b()}) mi{i}.hit({c.w()}, {c.b()});')} end")
    if c.r.random() < .5: c.top.append(f"logic [7:0] mp{i}; always_ff @({c.e()} {c.p(k, c.ck())}) mp{i} <= mi{i}.peek({c.b()});"); return f"(mc{i} ^ mp{i})"
    return f"(mc{i} + mi{i}.n)"


def clsv(c, i):
    c.mods.append(f"class Kl{i} #(int W = 8); static logic [W-1:0] n = {c.r.randrange(200)}; static function logic [W-1:0] f(input logic [W-1:0] x); {c.p('n = n + x;', 'if (x[0]) n = n ^ x;')} return n; endfunction static function logic [7:0] g(input logic [7:0] x); logic [7:0] r = 0; for (int i = 0; i < 8; i++) r[i] = x[7 - i]; return r; endfunction endclass")
    c.top.append(f"logic [7:0] kq{i}; always_ff @({c.edge(0)[0]}) if ({c.b()}) kq{i} <= Kl{i}#(8)::f({c.w()}); else kq{i} <= Kl{i}#(8)::g({c.w()}){c.p('', f' ^ Kl{i}#(8)::n')};"); return f"kq{i}"


def bound(c, i):
    c.mods.append(f"module Bt{i}(input ck, input [7:0] d, output logic [7:0] q); logic [7:0] in_; always_ff @(posedge ck) begin in_ <= d; q <= in_ + 1; end endmodule\nmodule Bm{i} #(parameter K = 1)(input c, input [7:0] x); logic [7:0] sum; always_ff @({c.p('posedge', 'negedge')} c) if (x[K]) sum <= sum + x; endmodule\nbind Bt{i} Bm{i} #({c.r.randrange(8)}) mon(.c(ck), .x({c.p('in_', 'q ^ d', 'in_')}));")
    c.top.append(f"wire [7:0] bq{i}; Bt{i} bt{i}({c.ck()}, {c.w()}, bq{i});"); return f"(bq{i} ^ bt{i}.mon.sum)"


def nested(c, i):
    c.mods.append(f"module In{i}(input logic kk, input logic [7:0] dd = 8'd{c.r.randrange(256)}, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + {c.p('q', 'z')}; endmodule")
    c.top.append(f"wire [7:0] nz{i}, nq{i}; if (1) begin : nb{i} wire kk = {c.ck()}; wire [7:0] dd = {c.w()}; {'wire ee = ' + c.b() + ';'} In{i} u({c.p('.*', '.kk, .dd, .ee(' + c.b() + ')', '.kk, .dd(), .ee()', '.kk, .dd')}, .q(nq{i}), .z(nz{i})); end")
    return f"(nq{i} ^ nz{i})"


def inexpr(c, i):
    e, rst = c.edge(.4); x = c.p(f"if ((t = t + {c.w()}) > 8'd99) n <= t; else n <= (t ^= 8'h55);", f"m[p++] <= {c.w()}; if ({c.b()}) m[p] <= n; n <= m[p ^ 1] + p;", f"n <= (t = {c.w()}) + 1; t = t + n;", f"for (int j = 0, k = 7; j < k; j++, k--) begin n[j] <= t[k]; t[j] = t[k] ^ t[j]; end t += {c.w()};", f"foreach (g[, j]) g[t[0]][j] <= {c.w()} + 8'(j); t = t + 1; n <= g[t[1]][t[2]];", f"begin : lp for (int j = 0; j < 8; j++) begin automatic logic [7:0] z = t; if (z[j]) begin n <= 8'(j); disable lp; end z++; t = z; end end")
    c.top.append(f"logic [7:0] n{i}, t{i}; logic [7:0] m{i} [0:3]; logic [1:0] p{i}; logic [7:0] g{i} [0:1][0:1]; always @({e}) {f'if ({rst}) begin n{i} <= 0; t{i} = 3; p{i} = 0; end else ' if rst else ''}begin " + __import__('re').sub(r"\b([ntmpg])\b(?!')", lambda q: q.group(1) + str(i), x.replace("a[", "a[")) + " end"); return f"(n{i} + t{i})"


def ddr(c, i):
    k = c.ck(); rs = c.rs(); c.top.append(f"logic [3:0] dp{i}, dn{i}, dm{i}; always_ff @(posedge {k} or negedge {rs}) if (!{rs}) dp{i} <= 0; else {{dp{i}, dm{i}}} <= {c.w()}; always_ff @(negedge {k}) dn{i} <= dm{i}; wire [3:0] dd{i} = {k} ? dp{i} : dn{i};"); c.words.append(f"{{4'd0, dn{i}}}") if 0 else None
    c.top.append(f"logic [3:0] ds{i}; always_ff @({c.e()} {c.ck()}) ds{i} <= dd{i};"); return f"{{dd{i}, ds{i}}}"


def odd(c, i):
    k = c.ck(); c.top.append(f"logic [1:0] op{i}, on{i}; always_ff @(posedge {k} or negedge rst_n) if (!rst_n) op{i} <= 0; else op{i} <= op{i} == 2 ? 0 : op{i} + 1; always_ff @(negedge {k} or negedge rst_n) if (!rst_n) on{i} <= 0; else on{i} <= op{i}; wire oc{i} = (op{i} == 2) | (on{i} == 2); logic [7:0] oq{i}; always_ff @(posedge oc{i}) oq{i} <= oq{i} + {c.w()};"); c.clocks.append(f"oc{i}") if c.r.random() < .4 else None; return f"oq{i}"


def cmux(c, i):
    k, l = c.cks[0], c.cks[-1]; s = c.b(); c.top.append(f"logic s0{i}, s1{i}, r0{i}, r1{i}; wire sl{i} = {s}; always_ff @(posedge {k} or negedge rst_n) if (!rst_n) r0{i} <= 0; else r0{i} <= !sl{i} & !s1{i}; always_ff @(negedge {k} or negedge rst_n) if (!rst_n) s0{i} <= 0; else s0{i} <= r0{i}; always_ff @(posedge {l} or negedge rst_n) if (!rst_n) r1{i} <= 0; else r1{i} <= sl{i} & !s0{i}; always_ff @(negedge {l} or negedge rst_n) if (!rst_n) s1{i} <= 0; else s1{i} <= r1{i}; wire cx{i} = ({k} & s0{i}) | ({l} & s1{i}); logic [7:0] cq{i}; always_ff @(posedge cx{i} or negedge rst_n) if (!rst_n) cq{i} <= 0; else cq{i} <= cq{i} + 1;"); c.clocks.append(f"cx{i}"); return f"cq{i}"


def pulse(c, i):
    k, l = c.ck(), c.ck(); rs = c.rs(); c.top.append(f"logic pt{i}; logic [2:0] ps{i}; logic [7:0] ph{i}, pq{i}; wire pv{i} = {c.b()}; always_ff @(posedge {k} or negedge {rs}) if (!{rs}) {{pt{i}, ph{i}}} <= 0; else if (pv{i}) begin pt{i} <= ~pt{i}; ph{i} <= {c.w()}; end always_ff @(posedge {l} or negedge {rs}) if (!{rs}) ps{i} <= 0; else ps{i} <= {{ps{i}[1:0], pt{i}}}; wire pe{i} = ps{i}[2] ^ ps{i}[1]; always_ff @(posedge {l}) if (pe{i}) pq{i} <= ph{i};"); c.bits.append(f"pe{i}"); return f"pq{i}"


def afifo(c, i):
    k, l = c.ck(), c.ck(); D = c.p(2, 3); m = f"Af{i}"; c.mods.append(f"""module {m} #(parameter A = {D}, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {{wb, wg, full}} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {{~r2[A:A-1], r2[A-2:0]}}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {{r2, r1}} <= '0; else {{r2, r1}} <= {{r1, rg}}; always_ff @(posedge rc or negedge rn) if (!rn) {{w2, w1}} <= '0; else {{w2, w1}} <= {{w1, wg}};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; {c.p('assign q = m[rb[A-1:0]];', 'logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_;')} endmodule""")
    c.top.append(f"wire [7:0] fq{i}; wire ff{i}, fe{i}; {m} fi{i}(.wc({k}), .rc({l}), .rn({c.rs()}), .wr({c.b()}), .rd({c.b()}), .d({c.w()}), .q(fq{i}), .full(ff{i}), .empty(fe{i}));"); c.bits += [f"ff{i}", f"fe{i}"]; return f"fq{i}"


def spi(c, i):
    k = c.ck(); c.top.append(f"logic [7:0] sr{i}, so{i}; logic [2:0] sc{i}; logic sm{i}, sk{i}; wire se{i} = {c.b()}; always_ff @(posedge {k} or negedge rst_n) if (!rst_n) begin sk{i} <= 0; sc{i} <= 0; end else if (se{i}) begin sk{i} <= ~sk{i}; if (sk{i}) sc{i} <= sc{i} + 1; end always_ff @(posedge sk{i}) sr{i} <= {{sr{i}[6:0], sm{i}}}; always_ff @(negedge sk{i} or negedge rst_n) if (!rst_n) so{i} <= 8'hA5; else so{i} <= sc{i} == 7 ? {c.w()} : so{i} << 1; assign sm{i} = so{i}[7];"); return f"sr{i}"


def dualreg(c, i):
    """one register with two clocks, as a set and a clear on edges"""
    x, y = c.b(), c.rs(); c.top.append(f"logic [7:0] u2{i}; wire us{i} = {x}; always @({c.e()} {c.ck()} or posedge us{i}{c.p('', f' or negedge {y}')}) if (us{i}) u2{i} <= {c.w()}; else if (!{y}) u2{i} <= {c.k8()}; else u2{i} <= {c.w(f'u2{i}')};"); return f"u2{i}"


def shadow(c, i):
    """latches as a memory written by a gated pulse of the clock"""
    k = c.ck(); W = c.p(8, 4); c.top.append(f"logic [7:0] la{i} [0:3]; logic [1:0] lw{i}; logic [7:0] ld{i}; logic le{i}; always_ff @(posedge {k}) begin lw{i} <= {c.w2()}; ld{i} <= {c.w()}; le{i} <= {c.b()}; end for (genvar g = 0; g < 4; g++) begin : lg{i} wire ws = le{i} & (lw{i} == g) & ~{k}; always_latch if (ws) la{i}[g] <= ld{i}; end"); return f"(la{i}[{c.w2()}] ^ la{i}[2])"


def fsm(c, i):
    e, rst = c.edge(1); c.top.append(f"typedef enum logic [2:0] {{ID{i}, RD{i} = 3, WR{i}, DN{i} = 7}} ts{i}; ts{i} st{i}, nx{i}; logic [7:0] ct{i}; logic bz{i}; always_comb begin nx{i} = st{i}; bz{i} = 1; {c.p('unique ', 'priority ', '')}case (st{i}) ID{i}: begin bz{i} = 0; if ({c.b()}) nx{i} = RD{i}; end RD{i}: nx{i} = ct{i}[1:0] == 3 ? WR{i} : RD{i}; WR{i}: if ({c.b()}) nx{i} = DN{i}; DN{i}: nx{i} = ID{i}; default: nx{i} = ID{i}; endcase end always_ff @({e}) if ({rst}) begin st{i} <= ID{i}; ct{i} <= '0; end else begin st{i} <= nx{i}; if (bz{i}) ct{i} <= ct{i} + 1; else ct{i} <= {c.w()}; end"); c.bits.append(f"bz{i}"); return f"(ct{i} ^ 8'(st{i}))"


def arb(c, i):
    e, rst = c.edge(1); N = c.p(3, 4); c.top.append(f"logic [{N-1}:0] gr{i}, rq{i}, mk{i}; assign rq{i} = {N}'({c.w()}); always_comb begin gr{i} = '0; for (int j = 0; j < {N}; j++) if (rq{i}[j] & mk{i}[j]) begin gr{i}[j] = 1; break; end if (gr{i} == 0) for (int j = {N-1}; j >= 0; j--) if (rq{i}[j]) begin gr{i} = '0; gr{i}[j] = 1; end end always_ff @({e}) if ({rst}) mk{i} <= '1; else if (|gr{i}) mk{i} <= ~((gr{i} << 1) - 1); logic [7:0] ax{i}; always_comb begin ax{i} = 0; for (int j = 0; j < {N}; j++) ax{i} |= {{8{{gr{i}[j]}}}} & ({c.w()} + 8'(j)); end"); return f"(ax{i} ^ {{4'd0, 4'(gr{i})}})"


def tribus(c, i):
    c.top.append(f"wire [7:0] tb{i}; wire [1:0] te{i} = {c.w2()}; assign tb{i} = te{i} == 0 ? {c.w()} : 'z; assign tb{i} = te{i} == 1 ? {c.w()} : 'z; assign tb{i} = te{i}[1] ? {c.w()} : 'z; logic [7:0] tq{i}; always_ff @({c.edge(0)[0]}) if ({c.b()}) tq{i} <= tb{i};"); return f"tq{i}"


def statics(c, i):
    e, rst = c.edge(0); c.top.append(f"logic [7:0] sv{i}; always @({e}) begin : sb{i} static logic [7:0] acc = {c.r.randrange(256)}; {c.p('automatic ', '')}logic [7:0] loc; {c.p('loc = 1;', f'if ({c.b()}) loc = {c.w()}; else loc = 0;')} for (int j = 0; j < 3; j++) begin loc = loc + {c.w()}; if (loc[j]) continue; acc = acc ^ loc; end sv{i} <= acc; end logic [7:0] sr{i}; always_ff @({c.p(e, c.edge(0)[0])}) sr{i} <= sb{i}.acc + 1;".replace(f"sr{i}", f"sx{i}")); return f"(sv{i} ^ sx{i})"


def cam(c, i):
    e, rst = c.edge(1); c.top.append(f"typedef struct packed {{logic v; logic [3:0] tag; logic [2:0] d;}} ce{i}; ce{i} [3:0] cm{i}; logic [1:0] cp{i}; always_ff @({e}) if ({rst}) begin cp{i} <= 0; foreach (cm{i}[j]) cm{i}[j].v <= 0; end else if ({c.b()}) begin cm{i}[cp{i}] <= '{{v: 1, tag: 4'({c.w()}), d: 3'({c.w()})}}; cp{i} <= cp{i} + 1; end else if ({c.b()}) cm{i}[{c.w2()}].v <= 0; logic [7:0] co{i}; always_comb begin co{i} = 8'hff; for (int j = 0; j < 4; j++) if (cm{i}[j].v && cm{i}[j].tag == 4'({c.w()})) co{i} = {{cm{i}[j].d, 5'(j)}}; end"); return f"co{i}"


def prim(c, i):
    c.mods.append(f"primitive Up{i}(o, c, e); output o; input c, e; table 0 ? : 0; 1 0 : 0; 1 1 : 1; endtable endprimitive"); k = c.ck(); c.top.append(f"logic pl{i}; always_latch if (!{k}) pl{i} = {c.b()}; wire pg{i}, pn{i}; Up{i} (pg{i}, {k}, pl{i}); not (pn{i}, pg{i}); logic [7:0] po{i}; always_ff @({c.p(f'posedge pg{i}', f'negedge pn{i}', f'posedge pn{i}')}) po{i} <= {c.w()};"); return f"po{i}"


ALL = [callin, bound, nested, inexpr, inexpr, ddr, odd, cmux, pulse, afifo, spi, dualreg, shadow, fsm, arb, tribus, statics, cam, prim]


def make(name, r, pool=ALL, few=(3, 5)):
    c = hb.C(name, r)
    for i, f in enumerate(r.choices(pool, k=r.randint(*few))):
        e = f(c, i); c.top.append(f"wire [7:0] w{i}_ = {e};"); c.words.append(f"w{i}_")
        if r.random() < .3: r.choice([hb.reg, hb.cells if NOLAT else hb.lat, hb.cells])(c)
    hb.reg(c); outs = [w for w in c.words if w not in ("a", "b")]; bits = [x for x in c.bits if x not in ("en", "f")]
    return f"//C {','.join(f'{k}={c.per[k]}' for k in c.cks)} rst_n\n" + "\n".join(c.mods) + f"\nmodule {name}({''.join(f'input {k}, ' for k in c.cks)}input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [{8 * len(outs) - 1}:0] o, output [{len(bits)}:0] p);\n" + "\n".join(c.top) + f"\nassign o = {{{', '.join(outs)}}}; assign p = {{1'b0{''.join(', ' + b for b in bits)}}};\nendmodule\n"
