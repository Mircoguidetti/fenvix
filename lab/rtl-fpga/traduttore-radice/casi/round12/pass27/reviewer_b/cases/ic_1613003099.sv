//C clk=4@0,ck=4@1 rst
module K1 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module K3(input ck, input e, input te, output g); logic l; always_latch if (!ck) l = e | te; assign g = ck & l; endmodule
module Af3 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module case_1613003099(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [47:0] o, output [3:0] p); wire rst_n = ~rst;
wire k1; K1 #(3) k1_i(.ck(ck), .an(rst_n), .rn(k1));
wire [7:0] w0_ = b;
logic [7:0] q2 = 8'd22; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q2 <= 8'd134; else if (w0_[3]) q2 <= w0_;
wire [7:0] w1_ = q2;
wire k3; K3 k3_i(.ck(clk), .e((k1 ^ b[5])), .te(1'b0), .g(k3));
wire [7:0] w2_ = w1_;
wire [7:0] fq3; wire ff3, fe3; Af3 fi3(.wc(k3), .rc(clk), .rn(rst_n), .wr(k1), .rd((k1 ^ w2_[2])), .d(q2), .q(fq3), .full(ff3), .empty(fe3));
wire [7:0] w3_ = fq3;
logic [7:0] q4 = 8'd159; always_ff @(posedge clk or negedge k1) if (!k1) q4 <= 8'd164; else q4 <= q4;
assign o = {w0_, q2, w1_, w2_, w3_, q4}; assign p = {1'b0, k1, ff3, fe3};
endmodule
