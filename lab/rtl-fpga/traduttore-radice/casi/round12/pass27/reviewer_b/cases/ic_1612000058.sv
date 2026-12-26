//C clk=4@0,ck=4@1 rst_n
module Af1 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; endmodule
module case_1612000058(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [39:0] o, output [2:0] p);
logic [7:0] la0 [0:3]; logic [1:0] lw0; logic [7:0] ld0; logic le0; always_ff @(posedge clk) begin lw0 <= 2'(a); ld0 <= {b[0:0], b[7:4]}; le0 <= f; end for (genvar g = 0; g < 4; g++) begin : lg0 wire ws = le0 & (lw0 == g) & ~clk; always_latch if (ws) la0[g] <= ld0; end
wire [7:0] w0_ = (la0[2'(a)] ^ la0[2]);
wire [7:0] fq1; wire ff1, fe1; Af1 fi1(.wc(ck), .rc(ck), .rn(rst_n), .wr(b[7]), .rd(f), .d((en ? a : b)), .q(fq1), .full(ff1), .empty(fe1));
wire [7:0] w1_ = fq1;
logic [7:0] q1 = 8'd115; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 8'd236; else q1 <= (w1_ & a);
logic [3:0] dp2, dn2, dm2; always_ff @(posedge ck or negedge rst_n) if (!rst_n) dp2 <= 0; else {dp2, dm2} <= (w0_[7] ? q1 : w0_); always_ff @(negedge ck) dn2 <= dm2; wire [3:0] dd2 = ck ? dp2 : dn2;
logic [3:0] ds2; always_ff @(posedge ck) ds2 <= dd2;
wire [7:0] w2_ = {dd2, ds2};
logic [7:0] q2 = 8'd50; always_ff @(negedge ck) if (!en) q2 <= (w2_ ^ w0_);
assign o = {w0_, w1_, q1, w2_, q2}; assign p = {1'b0, ff1, fe1};
endmodule
