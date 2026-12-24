"""generatore mio G3: piccoli sistemi con i blocchi che un progettista vero mette insieme (con moduli e gerarchia): celle ICG, divisori, sincronizzatori, reset sincronizzati,
handshake fra clock, fifo, banchi di registri con latch, macchine a stati, uart, spi con sck fatto dentro, timer, arbitri, pipeline con valid/ready, contatori gray, impulsi usati come clock."""
import random
LIB = """
module ff_sync #(parameter N = 2, parameter R = 1'b0)(input clk, input rst_n, input d, output q); (* ASYNC_REG = "TRUE" *) reg [N-1:0] s; always @(posedge clk or negedge rst_n) if (!rst_n) s <= {N{R}}; else s <= {s[N-2:0], d}; assign q = s[N-1]; endmodule
module rst_sync(input clk, input arst_n, input test, output rst_n); reg a, b; always @(posedge clk or negedge arst_n) if (~arst_n) {b, a} <= 2'b00; else {b, a} <= {a, 1'b1}; assign rst_n = test ? arst_n : b; endmodule
module icg(input clk, input en, input te, output gclk); reg q; always_latch if (~clk) q = en | te; assign gclk = clk & q; endmodule
module icg_n(input clk, input en, output gclk); reg q; always @(clk or en) if (clk) q <= en; assign gclk = clk | ~q; endmodule
module icg_ff(input clk, input en, output gclk); reg q = 0; always @(negedge clk) q <= en; assign gclk = clk & q; endmodule
module clkdiv #(parameter N = 2)(input clk, input rst_n, output reg o); reg [3:0] c; always @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; o <= 0; end else if (c == N - 1) begin c <= 0; o <= ~o; end else c <= c + 1; endmodule
module clkdiv_b(input clk, input rst_n, output o); reg [1:0] c = 0; always @(posedge clk or negedge rst_n) if (!rst_n) c = 0; else c = c + 1; assign o = c[1]; endmodule
module clkmux(input a, input b, input sel, input rst_n, output o); reg s0, s1; always @(negedge a or negedge rst_n) if (!rst_n) s0 <= 1; else s0 <= ~sel & ~s1; always @(negedge b or negedge rst_n) if (!rst_n) s1 <= 0; else s1 <= sel & ~s0; assign o = (a & s0) | (b & s1); endmodule
module pulse_x(input ca, input ra_n, input cb, input rb_n, input p, output q); reg t; always @(posedge ca or negedge ra_n) if (!ra_n) t <= 0; else t <= t ^ p; reg [2:0] s; always @(posedge cb or negedge rb_n) if (!rb_n) s <= 0; else s <= {s[1:0], t}; assign q = s[2] ^ s[1]; endmodule
module fifo #(parameter W = 8, A = 2)(input clk, input rst_n, input push, input [W-1:0] d, input pop, output [W-1:0] q, output full, output empty); reg [W-1:0] mem [0:(1<<A)-1]; reg [A:0] w, r; assign empty = w == r; assign full = w == {~r[A], r[A-1:0]}; always @(posedge clk) if (push && !full) mem[w[A-1:0]] <= d; always @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; end else begin w <= w + (push && !full); r <= r + (pop && !empty); end assign q = mem[r[A-1:0]]; endmodule
module afifo #(parameter W = 8, A = 2)(input wc, input wr_n, input push, input [W-1:0] d, input rc, input rr_n, input pop, output [W-1:0] q, output full, output empty); reg [W-1:0] mem [(1<<A)-1:0]; reg [A:0] wb, wg, rb, rg, wq1, wq2, rq1, rq2; wire [A:0] wn = wb + (push & ~full); wire [A:0] rn = rb + (pop & ~empty); always @(posedge wc) if (push & ~full) mem[wb[A-1:0]] <= d; always @(posedge wc or negedge wr_n) if (!wr_n) {wb, wg} <= 0; else {wb, wg} <= {wn, (wn >> 1) ^ wn}; always @(posedge rc or negedge rr_n) if (!rr_n) {rb, rg} <= 0; else {rb, rg} <= {rn, (rn >> 1) ^ rn}; always @(posedge wc or negedge wr_n) if (!wr_n) {rq2, rq1} <= 0; else {rq2, rq1} <= {rq1, rg}; always @(posedge rc or negedge rr_n) if (!rr_n) {wq2, wq1} <= 0; else {wq2, wq1} <= {wq1, wg}; assign empty = rg == wq2; assign full = wg == {~rq2[A:A-1], rq2[A-2:0]}; assign q = mem[rb[A-1:0]]; endmodule
module rf_latch #(parameter W = 8)(input clk, input rst_n, input we, input [1:0] wa, input [W-1:0] wd, input [1:0] ra, output [W-1:0] rd); reg [W-1:0] m [0:3]; reg [W-1:0] wq; wire [3:0] g; always_ff @(posedge clk or negedge rst_n) if (!rst_n) wq <= 0; else if (we) wq <= wd; for (genvar i = 0; i < 4; i++) begin : w icg u(.clk(clk), .en(we && wa == i), .te(1'b0), .gclk(g[i])); always_latch if (!rst_n) m[i] = 0; else if (g[i]) m[i] = wq; end assign rd = m[ra]; endmodule
module rf #(parameter W = 8, N = 4)(input clk, input rst_n, input we, input [1:0] wa, input [W-1:0] wd, input [1:0] ra, output [W-1:0] rd); reg [W-1:0] m [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) m[i] <= W'(i * 7); else if (we && wa != 0) m[wa] <= wd; assign rd = (we && wa == ra && ra != 0) ? wd : m[ra]; endmodule
module ram_be #(parameter A = 3)(input clk, input ce, input [1:0] we, input [A-1:0] a, input [15:0] d, output reg [15:0] q); reg [15:0] m [0:(1<<A)-1]; integer i; always @(posedge clk) if (ce) begin for (i = 0; i < 2; i = i + 1) if (we[i]) m[a][i*8 +: 8] <= d[i*8 +: 8]; if (!(|we)) q <= m[a]; end endmodule
module ram_2p(input ca, input wa, input [2:0] aa, input [7:0] da, input cb, input [2:0] ab, output reg [7:0] qb); reg [7:0] m [0:7]; reg [2:0] ar; always @(posedge ca) if (wa) m[aa] <= da; always @(posedge cb) ar <= ab; always @* qb = m[ar]; endmodule
module fsm(input clk, input rst_n, input go, input stop, input [1:0] k, output reg busy, output reg [2:0] st, output reg pulse); localparam I = 3'd0, A = 3'd1, B = 3'd3, C = 3'd7; reg [2:0] n; always @* begin n = st; pulse = 1'b0; case (st) I: if (go) n = A; A: begin if (k == 2'd2) n = B; else if (stop) n = I; end B: begin pulse = 1'b1; n = C; end C: if (stop | &k) n = I; default: n = I; endcase end always @(posedge clk or negedge rst_n) if (!rst_n) begin st <= I; busy <= 0; end else begin st <= n; busy <= n != I; end endmodule
module spi(input clk, input rst_n, input go, input [7:0] d, input miso, output reg sck, output mosi, output reg cs, output reg [7:0] rx); reg [7:0] sh; reg [3:0] n; assign mosi = sh[7]; always @(posedge clk or negedge rst_n) if (!rst_n) begin cs <= 1; sck <= 0; n <= 0; sh <= 0; end else if (cs) begin sck <= 0; if (go) begin cs <= 0; sh <= d; n <= 8; end end else begin sck <= ~sck; if (sck) begin sh <= sh << 1; n <= n - 1; if (n == 1) cs <= 1; end end always @(posedge sck or posedge cs) if (cs) rx <= 0; else rx <= {rx[6:0], miso}; endmodule
module timer(input clk, input rst_n, input ld, input [7:0] v, output reg irq, output [7:0] c); reg [7:0] t; always @(posedge clk or negedge rst_n) if (!rst_n) begin t <= 8'hff; irq <= 0; end else if (ld) begin t <= v; irq <= 0; end else if (t != 0) begin t <= t - 1; irq <= t == 1; end assign c = t; endmodule
module arb(input clk, input rst_n, input [3:0] req, output reg [3:0] gnt); reg [1:0] p; integer i; reg f; always @* begin gnt = 0; f = 0; for (i = 0; i < 4; i = i + 1) if (!f && req[(p + i) % 4]) begin gnt[(p + i) % 4] = 1; f = 1; end end always @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else if (|gnt) p <= p + 1; endmodule
module pipe #(parameter W = 8)(input clk, input rst_n, input iv, output ir, input [W-1:0] id, output ov, input or_, output [W-1:0] od); reg v0, v1; reg [W-1:0] d0, d1; wire r1 = ~v1 | or_; assign ir = ~v0 | r1; assign ov = v1; assign od = d1; always @(posedge clk or negedge rst_n) if (!rst_n) {v0, v1} <= 0; else begin if (ir) v0 <= iv; if (r1) v1 <= v0; end always @(posedge clk) begin if (ir & iv) d0 <= id; if (r1 & v0) d1 <= d0 * 3 + 1; end endmodule
module ripple #(parameter N = 3)(input clk, input rst_n, output [N-1:0] q); wire [N:0] c; assign c[0] = clk; for (genvar i = 0; i < N; i++) begin : b reg t; always @(posedge c[i] or negedge rst_n) if (!rst_n) t <= 0; else t <= ~t; assign c[i+1] = ~t; assign q[i] = t; end endmodule
module lfsr #(parameter W = 8, parameter [W-1:0] P = 8'hb8)(input clk, input rst_n, input en, output reg [W-1:0] q); always @(posedge clk, negedge rst_n) if (!rst_n) q <= {{W-1{1'b0}}, 1'b1}; else if (en) q <= q[0] ? (q >> 1) ^ P : q >> 1; endmodule
module gray(input clk, input rst_n, input en, output [3:0] g); reg [3:0] b; always @(posedge clk or negedge rst_n) if (!rst_n) b <= 0; else b <= b + en; assign g = b ^ (b >> 1); endmodule
module ddr_out(input clk, input rst_n, input [1:0] d, output q); reg a, b; always @(posedge clk or negedge rst_n) if (!rst_n) a <= 0; else a <= d[0] ^ b; always @(negedge clk or negedge rst_n) if (!rst_n) b <= 0; else b <= d[1] ^ a; assign q = a ^ b; endmodule
module edge_det(input clk, input rst_n, input d, output r, output f); reg q; always @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= d; assign r = d & ~q; assign f = ~d & q; endmodule
module sr(input s, input r, output reg q); always @* if (r) q = 0; else if (s) q = 1; endmodule
module hs_x(input ca, input ra_n, input cb, input rb_n, input v, input [7:0] d, output rdy, output reg [7:0] q, output reg qv); reg req, ack; reg [7:0] h; reg [1:0] rs, as; assign rdy = req == as[1]; always @(posedge ca or negedge ra_n) if (!ra_n) begin req <= 0; as <= 0; end else begin as <= {as[0], ack}; if (v & rdy) begin req <= ~req; h <= d; end end always @(posedge cb or negedge rb_n) if (!rb_n) begin ack <= 0; rs <= 0; qv <= 0; q <= 0; end else begin rs <= {rs[0], req}; qv <= 0; if (rs[1] != ack) begin ack <= rs[1]; q <= h; qv <= 1; end end endmodule
"""
def module(name, r):
    two = r.random() < .45; L, outs = [], []; n = [0]; clocks = ["clk"] * 3 + (["clk2"] * 2 if two else []); resets = ["rst_n"] * 2; bits = ["en", "sel", "d[0]", "d[5]", "e[2]"]; words = ["d", "e"]; used = set(); late = []
    def nm(p): n[0] += 1; return f"{p}{n[0]}"
    B, Wd, C, Rn = (lambda: (r.choice(["", "", "", "~"]) + r.choice(bits))), (lambda: r.choice(words) if r.random() < .7 else f"({r.choice(words)} {r.choice('+^&-')} {r.choice(words)})"), (lambda: r.choice(clocks)), (lambda: r.choice(resets))
    def wire(p, w=1): x = nm(p); L.append(f" wire {f'[{w - 1}:0] ' if w > 1 else ''}{x};"); outs.append((x, w)); late.append((x, w)); return x
    def b_icg(): g = nm("gck"); L.append(f" wire {g}; " + r.choice([f"icg u_{g}(.clk({C()}), .en({B()}), .te(1'b0), .gclk({g}));", f"icg u_{g}(.clk({C()}), .en({B()} & {B()}), .te({B()}), .gclk({g}));", f"icg_n u_{g}({C()}, {B()}, {g});", f"icg_ff u_{g}({C()}, {B()}, {g});"])); clocks.append(g)
    def b_div(): g = wire("dck"); L.append(r.choice([f" clkdiv #({r.randint(1, 4)}) u_{g}({C()}, {Rn()}, {g});", f" clkdiv_b u_{g}({C()}, {Rn()}, {g});"])); clocks.append(g)
    def b_mux(): g = nm("mck"); L.append(f" wire {g}; clkmux u_{g}({C()}, {C()}, {B()}, {Rn()}, {g});"); clocks.append(g)
    def b_rst(): g = wire("rn"); L.append(r.choice([f" rst_sync u_{g}({C()}, {Rn()}, 1'b0, {g});", f" rst_sync u_{g}({C()}, {Rn()}, {B()}, {g});", f" assign {g} = {Rn()} & ~{r.choice(bits)};"])); resets.append(g)
    def b_sync(): g = wire("sy"); L.append(f" ff_sync #({r.randint(2, 3)}, 1'b{r.randrange(2)}) u_{g}({C()}, {Rn()}, {B()}, {g});")
    def b_pulse(): g = wire("px"); L.append(f" pulse_x u_{g}({C()}, {Rn()}, {C()}, {Rn()}, {B()}, {g});")
    def b_fifo(): q, f, e = wire("fq", 8), wire("ff"), wire("fe"); L.append(f" fifo #(8, {r.randint(1, 3)}) u_{q}({C()}, {Rn()}, {B()}, {Wd()}, {B()}, {q}, {f}, {e});")
    def b_afifo(): q, f, e = wire("aq", 8), wire("af"), wire("ae"); a, b = Rn(), Rn(); L.append(f" afifo #(8, {r.randint(2, 3)}) u_{q}({C()}, {a}, {B()}, {Wd()}, {C()}, {b}, {B()}, {q}, {f}, {e});")
    def b_rfl(): q = wire("lq", 8); w = r.choice(words); L.append(f" rf_latch u_{q}({C()}, {Rn()}, {B()}, {w}[1:0], {Wd()}, {r.choice(words)}[3:2], {q});")
    def b_rf(): q = wire("rq", 8); L.append(f" rf u_{q}(.clk({C()}), .rst_n({Rn()}), .we({B()}), .wa({r.choice(words)}[1:0]), .wd({Wd()}), .ra({r.choice(words)}[4:3]), .rd({q}));")
    def b_ram(): q = wire("mq", 16); L.append(f" ram_be u_{q}({C()}, {B()}, {{{B()}, {B()}}}, {r.choice(words)}[2:0], {{{r.choice(words)}, {r.choice(words)}}}, {q});"); words.append(f"{q}[11:4]") if False else None
    def b_ram2(): q = wire("pq", 8); L.append(f" ram_2p u_{q}({C()}, {B()}, {r.choice(words)}[2:0], {Wd()}, {C()}, {r.choice(words)}[6:4], {q});")
    def b_fsm(): a, s, p = wire("bz"), wire("st", 3), wire("pl"); L.append(f" fsm u_{a}({C()}, {Rn()}, {B()}, {B()}, {r.choice(words)}[1:0], {a}, {s}, {p});"); clocks.append(a) if r.random() < .12 else None
    def b_spi(): k, m, c, x = wire("sck"), wire("mo"), wire("cs"), wire("rx", 8); L.append(f" spi u_{k}({C()}, {Rn()}, {B()}, {Wd()}, {B()}, {k}, {m}, {c}, {x});")
    def b_timer(): i, c = wire("irq"), wire("tc", 8); L.append(f" timer u_{i}({C()}, {Rn()}, {B()}, {Wd()}, {i}, {c});")
    def b_arb(): g = wire("gn", 4); L.append(f" arb u_{g}({C()}, {Rn()}, {r.choice(words)}[3:0], {g});")
    def b_pipe(): a, b, c = wire("ir"), wire("ov"), wire("od", 8); L.append(f" pipe u_{a}({C()}, {Rn()}, {B()}, {a}, {Wd()}, {b}, {B()}, {c});")
    def b_ripple(): g = wire("rp", 3); L.append(f" ripple u_{g}({C()}, {Rn()}, {g});"); clocks.append(f"{g}[{r.randrange(3)}]") if r.random() < .3 else None; bits.append(f"{g}[2]")
    def b_lfsr(): g = wire("lf", 8); L.append(f" lfsr u_{g}({C()}, {Rn()}, {B()}, {g});")
    def b_gray(): g = wire("gy", 4); L.append(f" gray u_{g}({C()}, {Rn()}, {B()}, {g});")
    def b_ddr(): g = wire("dd"); L.append(f" ddr_out u_{g}({C()}, {Rn()}, {{{B()}, {B()}}}, {g});")
    def b_edge(): a, b = wire("re"), wire("fe"); L.append(f" edge_det u_{a}({C()}, {Rn()}, {B()}, {a}, {b});"); clocks.append(a) if r.random() < .06 else None
    def b_sr(): a = wire("sr"); L.append(f" sr u_{a}({B()}, {r.choice(['~' + Rn(), B()])}, {a});")
    def b_hs(): a, q, v = wire("hr"), wire("hq", 8), wire("hv"); L.append(f" hs_x u_{a}({C()}, {Rn()}, {C()}, {Rn()}, {B()}, {Wd()}, {a}, {q}, {v});")
    kinds = [b_icg] * 4 + [b_div] * 3 + [b_mux, b_rst, b_rst, b_rst, b_sync, b_pulse, b_fifo, b_afifo, b_afifo, b_rf, b_rf, b_ram, b_ram2, b_ram2, b_fsm, b_fsm, b_spi, b_spi, b_timer, b_arb, b_pipe, b_ripple, b_lfsr, b_gray, b_ddr, b_ddr, b_edge, b_sr, b_hs, b_hs] + ([b_rfl] if r.random() < .1 else [])
    for k in r.choices(kinds, k=r.randint(4, 10)):
        k()
        for x, w in late:
            if w in (1, 8) and not (k is b_div and f"clkdiv_b u_{x}(" in L[-1] and r.random() < .9): (bits if w == 1 else words).append(x)
        late.clear()
    q = nm("acc"); L.append(f" reg [7:0] {q}; always @(posedge {C()} or negedge {Rn()}) if (!rst_n) {q} <= 8'h5a; else {q} <= {q} + {Wd()};" if False else f" reg [7:0] {q}; always @(posedge {C()}) {q} <= {q} ^ {Wd()};"); outs.append((q, 8))
    text = "\n".join(L); need, todo = [], [text]; mods = {m.split("(")[0].split("#")[0].split()[1]: m for m in LIB.strip().split("\n")}
    import re
    while todo:
        t = todo.pop()
        for k, m in mods.items():
            if k not in need and re.search(rf"\b{k}\b (?:#|\w+\()", t): need.append(k); todo.append(m.split(";", 1)[1])
    fence = r.random() < .3; body = "\n".join(mods[k].replace(");", ");\n /* verilator no_inline_module */", 1) if fence and r.random() < .5 else mods[k] for k in need)
    per = "clk=2" + ("," + r.choice(["clk2=2", "clk2=4", "clk2=6@1", "clk2=6@2", "clk2=10@3", "clk2=4@1", "clk2=8@3"]) if two else ""); tot = sum(w for _, w in outs)
    return f"//C {per}\n{body}\nmodule {name}(input clk{', input clk2' if two else ''}, input rst_n, input en, input sel, input [7:0] d, input [7:0] e, output [{tot - 1}:0] o);\n{text}\n assign o = {{{', '.join(x for x, _ in outs)}}};\nendmodule\n"
