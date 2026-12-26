//C clk=2@0 rst_n
primitive Up1(o, c, e); output o; input c, e; table 0 ? : 0; 1 0 : 0; 1 1 : 1; endtable endprimitive
module Af2 #(parameter A = 2, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module case_1627008006(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [47:0] o, output [2:0] p);
wire [7:0] tb0; wire [1:0] te0 = 2'(a); assign tb0 = te0 == 0 ? (b ^ 8'd192) : 'z; assign tb0 = te0 == 1 ? (!f ? a : a) : 'z; assign tb0 = te0[1] ? {b[2:0], b[7:4]} : 'z; logic [7:0] tq0; always_ff @(posedge clk) if (f) tq0 <= tb0;
wire [7:0] w0_ = tq0;
logic pl1; always_latch if (!clk) pl1 = (en ^ b[7]); wire pg1, pn1; Up1 (pg1, clk, pl1); not (pn1, pg1); logic [7:0] po1; always_ff @(posedge pn1) po1 <= (w0_ + 8'd101);
wire [7:0] w1_ = po1;
wire [7:0] fq2; wire ff2, fe2; Af2 fi2(.wc(clk), .rc(clk), .rn(rst_n), .wr(f), .rd(en), .d((f ? a : a)), .q(fq2), .full(ff2), .empty(fe2));
wire [7:0] w2_ = fq2;
logic [7:0] n3, t3; logic [7:0] m3 [0:3]; logic [1:0] p3; logic [7:0] g3 [0:1][0:1]; always @(negedge clk or negedge rst_n) if (!rst_n) begin n3 <= 0; t3 = 3; p3 = 0; end else begin begin : lp for (int j = 0; j < 8; j++) begin automatic logic [7:0] z = t3; if (z[j]) begin n3 <= 8'(j); disable lp; end z++; t3 = z; end end end
wire [7:0] w3_ = (n3 + t3);
struct packed {logic c; logic r; logic [5:0] x;} k1; assign k1.c = clk; assign k1.r = rst_n; assign k1.x = 6'({b[2:0], a[7:4]});
logic [7:0] q2; always_ff @(posedge clk or negedge rst_n or negedge k1.r) if (!rst_n) q2 <= 8'd42; else if (!k1.r) q2 <= 8'd151; else q2 <= b;
assign o = {w0_, w1_, w2_, w3_, k1, q2}; assign p = {1'b0, ff2, fe2};
endmodule
