// weight-stationary with double buffered weights, clock gating per column, zero gating, sparse index match, output fifo w/ almost full backpressure; written by four "teams"
interface vr #(parameter type T = logic [7:0]) (input logic clk); logic v, r; T d; modport src (output v, d, input r); modport dst (input v, d, output r); endinterface
package e1p; typedef logic signed [7:0] i8; typedef logic signed [23:0] i24; typedef struct packed {i8 [3:0] x; logic [3:0] nz; logic last;} act_t; typedef struct packed {i24 [3:0] y; logic last;} res_t; endpackage
module col import e1p::*; #(parameter ID = 0) (input logic clk, rst_n, test_en, input logic go, bufsel, wl, input logic [1:0] wr, input i8 wd, input act_t a, output i24 y);
  i8 [1:0][3:0] w; logic cg, gc; always_latch if (!clk) cg <= go | test_en | ~rst_n; assign gc = clk & cg;
  always @(posedge clk) if (wl) w[~bufsel][wr] <= wd;
  i24 sum; always @(*) begin : adder integer i; sum = 24'sd0; for (i = 0; i < 4; i = i + 1) if (a.nz[i]) sum = sum + $signed(a.x[i]) * $signed(w[bufsel][i]); end
  always_ff @(posedge gc or negedge rst_n) if (!rst_n) y <= '0; else if (go) y <= sum + ID;
endmodule
module ofifo #(parameter type T = logic [7:0], parameter D = 5) (input logic clk, rst_n, vr.dst i, vr.src o, output logic af);
  T m [D]; logic [$clog2(D)-1:0] w, r; logic [$clog2(D+1)-1:0] n; function automatic logic [$clog2(D)-1:0] inc(logic [$clog2(D)-1:0] p); return p == D-1 ? '0 : p + 1'b1; endfunction
  assign i.r = n != D, o.v = n != 0, o.d = m[r], af = n >= D - 2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '0; r <= '0; n <= '0; end else begin if (i.v & i.r) begin m[w] <= i.d; w <= inc(w); end if (o.v & o.r) r <= inc(r); n <= n + (i.v & i.r) - (o.v & o.r); end
endmodule
module e01 import e1p::*; (input logic clk, rst_n, te, input logic av, input act_t a, output logic ar, input logic wl, sw, input logic [3:0] wa, input logic [7:0] wd, output logic ov, input logic orr, output logic [95:0] oy, output logic ol);
  vr #(act_t) ai (clk); vr #(res_t) p (clk), o (clk); logic bs, af, v1, l1; i24 [3:0] y; logic adv;
  assign ai.v = av, ai.d = a, ar = ai.r, ai.r = !af; assign adv = ai.v & ai.r;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin bs <= 0; v1 <= 0; l1 <= 0; end else begin if (sw) bs <= ~bs; v1 <= adv; if (adv) l1 <= a.last; end
  generate for (genvar c = 0; c < 4; c++) begin : cols col #(.ID(c)) u (.clk, .rst_n, .test_en(te), .go(adv), .bufsel(bs), .wl(wl && wa[3:2] == c), .wr(wa[1:0]), .wd, .a(ai.d), .y(y[c])); end endgenerate
  assign p.v = v1, p.d = '{y: y, last: l1}; ofifo #(res_t) f (.clk, .rst_n, .i(p), .o(o), .af); assign ov = o.v, o.r = orr, oy = o.d.y, ol = o.d.last;
endmodule
