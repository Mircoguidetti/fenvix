//C clk=4@0 rst
module Af0 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; endmodule
module case_1613004113(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [87:0] o, output [2:0] p); wire rst_n = ~rst;
wire [7:0] fq0; wire ff0, fe0; Af0 fi0(.wc(clk), .rc(clk), .rn(rst_n), .wr(en), .rd(f), .d((b | 8'd9)), .q(fq0), .full(ff0), .empty(fe0));
wire [7:0] w0_ = fq0;
logic [7:0] q1 = 8'd56; always_ff @(posedge clk) if (w0_[3]) q1 <= (en ? b : w0_);
wire [7:0] w1_ = q1;
logic [7:0] q2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd162; else q2 <= (w1_ + w1_);
logic [3:0][7:0] g3_q;
for (genvar g = 0; g < 4; g++) begin : g3 logic [7:0] t; if (g[0] == 0) begin : e always_ff @(posedge clk or negedge rst_n) if (!rst_n) g3_q[g] <= 8'(g * 7); else if (q2[0]) g3_q[g] <= (w1_[7] ? a : a) + t; end
  else begin : o always_ff @(negedge clk) g3_q[g] <= (w1_[7] ? a : a) ^ t; end
  always_latch if (clk ^ g[0]) t = (w1_ + w1_); end
wire [7:0] w2_ = g3[3].t;
logic [7:0] q4; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q4 <= 8'd136; else if (ff0) q4 <= {q4[1:0], w0_[7:4]};
assign o = {w0_, q1, w1_, q2, g3_q[0], g3_q[1], g3_q[2], g3_q[3], g3[3].t, w2_, q4}; assign p = {1'b0, ff0, fe0};
endmodule
