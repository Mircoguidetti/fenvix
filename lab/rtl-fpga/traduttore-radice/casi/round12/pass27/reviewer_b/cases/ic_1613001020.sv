//C clk=4@0,ck=4@1 rst
module Af0 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; endmodule
module K2 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module Af3 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module case_1613001020(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [79:0] o, output [5:0] p); wire rst_n = ~rst;
wire [7:0] fq0; wire ff0, fe0; Af0 fi0(.wc(clk), .rc(clk), .rn(rst_n), .wr((en ^ a[5])), .rd(!f), .d(a), .q(fq0), .full(ff0), .empty(fe0));
wire [7:0] w0_ = fq0;
logic [3:0][7:0] g1_q;
for (genvar g = 0; g < 4; g++) begin : g1 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge ck or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if (f) g1_q[g] <= (w0_ & a) + t; end
  else begin : o always_ff @(posedge ck) g1_q[g] <= (w0_ & a) ^ t; end
  assign t = g1_q[g] >> 1; end
wire [7:0] w1_ = g1[3].t;
wire k2; K2 #(2) k2_i(.ck(clk), .an(rst_n), .rn(k2));
logic [7:0] u22; wire us2 = a[2]; always @(posedge ck or posedge us2) if (us2) u22 <= (w1_ & g1_q[2]); else if (!rst_n) u22 <= 8'd88; else u22 <= (k2 ? b : b);
wire [7:0] w2_ = u22;
wire [7:0] fq3; wire ff3, fe3; Af3 fi3(.wc(clk), .rc(clk), .rn(k2), .wr(!ff0), .rd((f | g1_q[2][7])), .d(g1_q[1]), .q(fq3), .full(ff3), .empty(fe3));
wire [7:0] w3_ = fq3;
logic [7:0] q3; always_ff @(posedge clk or negedge k2) if (!k2) q3 <= 8'd180; else q3 <= g1_q[1];
assign o = {w0_, g1_q[0], g1_q[1], g1_q[2], g1_q[3], g1[3].t, w1_, w2_, w3_, q3}; assign p = {1'b0, ff0, fe0, k2, ff3, fe3};
endmodule
