//C clk=2@0,ck=4@1 rst_n
module Af0 #(parameter A = 2, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module Bt2(input ck, input [7:0] d, output logic [7:0] q); logic [7:0] in_; always_ff @(posedge ck) begin in_ <= d; q <= in_ + 1; end endmodule
module Bm2 #(parameter K = 1)(input c, input [7:0] x); logic [7:0] sum; always_ff @(negedge c) if (x[K]) sum <= sum + x; endmodule
bind Bt2 Bm2 #(5) mon(.c(ck), .x(in_));
module In3(input logic kk, input logic [7:0] dd = 8'd223, input logic ee = 1'b1, output logic [7:0] q, z); assign z = dd + 1; always_ff @(posedge kk) if (ee) q <= dd + q; endmodule
module case_1633300129(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [2:0] p);
wire [7:0] fq0; wire ff0, fe0; Af0 fi0(.wc(ck), .rc(ck), .rn(rst_n), .wr((f | a[3])), .rd(b[2]), .d(b), .q(fq0), .full(ff0), .empty(fe0));
wire [7:0] w0_ = fq0;
logic [7:0] q1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q1 <= 8'd186; else if (en) q1 <= (q1 - b);
logic [7:0] n1, t1; logic [7:0] m1 [0:3]; logic [1:0] p1; logic [7:0] g1 [0:1][0:1]; always @(posedge clk or negedge rst_n) if (!rst_n) begin n1 <= 0; t1 = 3; p1 = 0; end else begin if ((t1 = t1 + b) > 8'd99) n1 <= t1; else n1 <= (t1 ^= 8'h55); end
wire [7:0] w1_ = (n1 + t1);
wire [7:0] bq2; Bt2 bt2(clk, (a & 8'd13), bq2);
wire [7:0] w2_ = (bq2 ^ bt2.mon.sum);
logic [7:0] l2a, l2b; always_latch if (ck) l2a = (w0_ - q1); always_latch if (!ck) l2b = l2a + 1;
wire [7:0] nz3, nq3; if (1) begin : nb3 wire kk = clk; wire [7:0] dd = (w2_ - b); wire ee = f; In3 u(.kk, .dd, .ee(ff0), .q(nq3), .z(nz3)); end
wire [7:0] w3_ = (nq3 ^ nz3);
logic [7:0] q3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 8'd40; else if (f) q3 <= (ff0 ? a : b);
assign o = {w0_, q1, w1_, w2_, l2a, l2b, w3_, q3}; assign p = {1'b0, ff0, fe0};
endmodule
