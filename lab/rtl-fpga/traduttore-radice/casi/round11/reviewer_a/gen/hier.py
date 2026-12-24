"""hier: code as in real chips. A package with an enum, a packed struct and functions; 1-3 modules with parameters (counter, fifo, fsm, shifter, arbiter, crc, regfile, handshake pipe, gray pointers),
instanced one or many times by generate, by name, with some outputs open or in concatenations; always_ff / always_comb / assign, unique case, casez, for with break by flag, tasks with outputs"""
import random


def module(name, r):
    P = name + "_p"; n = r.randint(2, 6); W = r.choice([3, 4, 8, 12, 16, 32, 33]); rst = r.choice(["sync", "async_n", "async"]); RP = "rst_n" if rst == "async_n" else "rst"
    ck = f"@(posedge clk{'' if rst == 'sync' else ' or negedge rst_n' if rst == 'async_n' else ' or posedge rst'})"; R = "!rst_n" if rst == "async_n" else "rst"
    states = [f"S{i}" for i in range(n)]; sb = max(1, (n - 1).bit_length()); onehot = r.random() < .3
    if onehot: sb = n
    en = ", ".join(f"{s}={sb}'d{1 << i if onehot else i}" for i, s in enumerate(states)); poly = r.getrandbits(W) | 1
    fields = [("op", r.randint(1, 4)), ("v", 1), ("data", W), ("tag", r.randint(1, 5))]; r.shuffle(fields)
    pk = f"""package {P}; typedef enum logic [{sb - 1}:0] {{{en}}} st_t; typedef struct packed {{ {' '.join(f'logic [{w - 1}:0] {f};' for f, w in fields)} }} req_t;
 localparam int N = {n}; localparam logic [{W - 1}:0] POLY = {W}'h{poly:x};
 function automatic logic [{W - 1}:0] crc(input logic [{W - 1}:0] c, input logic [{W - 1}:0] d); logic [{W - 1}:0] x; x = c ^ d; for (int i = 0; i < {r.randint(1, 8)}; i++) x = x[{W - 1}] ? (x << 1) ^ POLY : x << 1; return x; endfunction
 function automatic int unsigned ones(input logic [{W - 1}:0] d); int unsigned k; k = 0; foreach (d[i]) if (d[i]) k++; return k; endfunction
 function automatic logic [{W - 1}:0] rot(input logic [{W - 1}:0] d, input logic [2:0] by); return (d << by) | (d >> ({W} - by)); endfunction
endpackage
"""
    D = r.choice([2, 3, 4, 5, 8]); m = []
    # fifo
    full_reg = r.random() < .5
    m.append(f"""module {name}_fifo #(parameter int W = 8, parameter int D = 4, localparam int A = $clog2(D)) (input logic clk, {RP}, input logic push, pop, input logic [W-1:0] din, output logic [W-1:0] dout, output logic full, empty, output logic [A:0] cnt);
 logic [W-1:0] mem [D]; logic [A-1:0] rp, wp; wire do_push = push & ~full, do_pop = pop & ~empty;
 always_ff @(posedge clk) if (do_push) mem[wp] <= din;
 always_ff {ck} if ({R}) begin rp <= '0; wp <= '0; cnt <= '0; end else begin
  if (do_push) wp <= (wp == A'(D-1)) ? '0 : wp + 1'b1; if (do_pop) rp <= (rp == A'(D-1)) ? '0 : rp + 1'b1;
  {r.choice(["case ({do_push, do_pop}) 2'b10: cnt <= cnt + 1'b1; 2'b01: cnt <= cnt - 1'b1; default: ; endcase", "cnt <= cnt + do_push - do_pop;", "if (do_push ^ do_pop) cnt <= do_push ? cnt + 1 : cnt - 1;"])} end
 assign full = cnt == D; assign empty = ~|cnt; {r.choice(["assign dout = mem[rp];", "assign dout = empty ? '0 : mem[rp];", "always_ff @(posedge clk) if (do_pop) dout <= mem[rp];"])}
endmodule
""")
    # fsm
    arms = []
    for i, s in enumerate(states):
        a = r.choice(states); b = r.choice(states); arms.append(f"   {s}: begin {r.choice([f'if (go) nx = {a};', f'nx = go ? {a} : {b};', f'if (req.v && req.data[0]) nx = {a}; else if (stop) nx = {b};', f'nx = {a};'])} {r.choice(['busy = 1;', 'done = go;', f'acc_n = crc(acc, req.data);', 'acc_n = rot(acc, req.tag);', 'acc_n = acc + ones(req.data);', '', f'acc_n[{r.randrange(W)}] = stop;'])} end")
    q = r.choice(["unique case", "case", "priority case"]); two = r.random() < .5
    m.append(f"""module {name}_fsm import {P}::*; (input logic clk, {RP}, go, stop, input req_t req, output logic busy, done, output logic [{W - 1}:0] acc, output st_t st);
 st_t nx; logic [{W - 1}:0] acc_n;
 always_comb begin nx = st; busy = 0; done = 0; acc_n = acc;
  {q} (st)
{chr(10).join(arms)}
   default: nx = {states[0]};
  endcase end
 always_ff {ck} if ({R}) begin st <= {states[0]}; acc <= '{r.choice('01')}; end else begin st <= nx; acc <= acc_n; end
endmodule
""")
    # arbiter
    NR = r.choice([2, 3, 4, 5])
    m.append(f"""module {name}_arb #(parameter N = 4) (input clk, input {RP}, input [N-1:0] rq, output reg [N-1:0] gnt, output reg [$clog2(N)-1:0] idx, output any);
 reg [$clog2(N)-1:0] last; integer i; reg hit; {'reg [$clog2(N):0] k;' }
 always @* begin gnt = 0; idx = 0; hit = 0; k = 0;
  for (i = 0; i < N; i = i + 1) begin {r.choice(["k = last + 1 + i; if (k >= N) k = k - N;", "k = (last + 1 + i) % N;"])} if (rq[k[$clog2(N)-1:0]] && !hit) begin hit = 1; gnt[k[$clog2(N)-1:0]] = 1; idx = k[$clog2(N)-1:0]; end end end
 always {ck} if ({R}) last <= N-1; else if (hit) last <= idx; assign any = |rq;
endmodule
""")
    # lane, instanced by generate
    L = r.choice([2, 3, 4]); K = r.choice([5, 8, 9])
    m.append(f"""module {name}_lane #(parameter K = 8, ID = 0) (input clk, {RP}, input [K-1:0] a, b, input [2:0] op, input vi, output reg vo, output reg signed [K:0] y);
 reg signed [K:0] t; task calc(input [2:0] o, output reg signed [K:0] z); casez (o) 3'b000: z = a + b; 3'b001: z = $signed(a) - $signed(b); 3'b01?: z = {{1'b0, a & b}} ^ ID; 3'b1?0: z = $signed(a) >>> b[1:0]; default: z = {{a[0], b}}; endcase endtask
 always @* calc(op, t);
 always {ck} if ({R}) begin vo <= 0; y <= 0; end else begin vo <= vi; if (vi) y <= t; end
endmodule
""")
    top = f"""module {name} import {P}::*; (input clk, input {RP}, input [{W - 1}:0] di, input [7:0] ctl, input [{NR - 1}:0] rq, input [{L * K - 1}:0] la, lb, input [{L - 1}:0] lv, input [4:0] tg,
 output [{W - 1}:0] fo, acc, output full, empty, output [{D.bit_length() if D & (D - 1) else D.bit_length()}:0] cnt, output busy, done, output [{NR - 1}:0] gnt, output any, output [{L * (K + 1) - 1}:0] ly, output [{L - 1}:0] lvo, output [{sb - 1}:0] sto, output [31:0] mix);
 req_t rq_in, rq_q; assign rq_in = '{{op: ctl[3:0], v: ctl[0], data: di, tag: tg}};
 always_ff @(posedge clk) {r.choice(["rq_q <= rq_in;", "if (ctl[1]) rq_q <= rq_in; else rq_q.v <= 1'b0;", "begin rq_q <= rq_in; rq_q.tag <= rq_q.tag + 1; end"])}
 st_t st; assign sto = st; wire [{W - 1}:0] fin; wire [$clog2({NR})-1:0] ix; wire [{W - 1}:0] fdout; assign fo = fdout;
 {name}_fsm u_fsm (.clk, .{RP}, .go(ctl[2]), .stop(ctl[3]), .req(rq_q), .busy, .done, .acc, .st);
 {name}_fifo #(.W({W}), .D({D})) u_f (.clk(clk), .{RP}({RP}), .push(ctl[4]), .pop(ctl[5]{r.choice(['', ' & ~busy'])}), .din({r.choice(['di', 'acc', 'crc(di, acc)'])}), .dout(fdout), .full, .empty, .cnt(cnt));
 {name}_arb #({NR}) u_a (clk, {RP}, rq, gnt, ix, any);
 genvar g; generate for (g = 0; g < {L}; g = g + 1) begin : lanes
   if (g % 2 == {r.randrange(2)}) begin : odd {name}_lane #(.K({K}), .ID(g)) u (.clk(clk), .{RP}({RP}), .a(la[g*{K} +: {K}]), .b(lb[g*{K} +: {K}]), .op(ctl[7:5]), .vi(lv[g]), .vo(lvo[g]), .y(ly[g*{K + 1} +: {K + 1}])); end
   else begin : even wire v1; wire [{K}:0] y1; {name}_lane #({K}, g+3) u0 (clk, {RP}, la[g*{K} +: {K}], lb[g*{K} +: {K}], ctl[4:2], lv[g], v1, y1); {name}_lane #({K}) u1 (clk, {RP}, y1[{K - 1}:0], y1[{K}:1], ctl[6:4], v1, lvo[g], ly[g*{K + 1} +: {K + 1}]); end
 end endgenerate
 logic [31:0] mx; always_comb begin mx = '0; for (int i = 0; i < {W}; i++) begin mx[i % 32] ^= di[i] & fdout[i]; end mx += ones(acc) * ix; end assign mix = mx;
endmodule
"""
    return pk + "".join(m) + top
