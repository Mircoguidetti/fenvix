//C clk=4@0 rst
module K1 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module Af1 #(parameter A = 2, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; logic [W-1:0] q_; always_ff @(posedge rc) if (rd) q_ <= m[rb[A-1:0]]; assign q = q_; endmodule
module case_1613005012(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [31:0] o, output [3:0] p); wire rst_n = ~rst;
logic [7:0] sr0, so0; logic [2:0] sc0; logic sm0, sk0; wire se0 = a[0]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk0 <= 0; sc0 <= 0; end else if (se0) begin sk0 <= ~sk0; if (sk0) sc0 <= sc0 + 1; end always_ff @(posedge sk0) sr0 <= {sr0[6:0], sm0}; always_ff @(negedge sk0 or negedge rst_n) if (!rst_n) so0 <= 8'hA5; else so0 <= sc0 == 7 ? (b - 8'd58) : so0 << 1; assign sm0 = so0[7];
wire [7:0] w0_ = sr0;
wire k1; K1 #(2) k1_i(.ck(clk), .an(rst_n), .rn(k1));
wire [7:0] fq1; wire ff1, fe1; Af1 fi1(.wc(clk), .rc(clk), .rn(rst_n), .wr(k1), .rd(!f), .d((a ^ w0_)), .q(fq1), .full(ff1), .empty(fe1));
wire [7:0] w1_ = fq1;
logic s02, s12, r02, r12; wire sl2 = fe1; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r02 <= 0; else r02 <= !sl2 & !s12; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s02 <= 0; else s02 <= r02; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r12 <= 0; else r12 <= sl2 & !s02; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s12 <= 0; else s12 <= r12; wire cx2 = (clk & s02) | (clk & s12); logic [7:0] cq2; always_ff @(posedge cx2 or negedge rst_n) if (!rst_n) cq2 <= 0; else cq2 <= cq2 + 1;
wire [7:0] w2_ = cq2;
logic [7:0] q2; always_ff @(negedge clk or negedge k1) if (!k1) q2 <= 8'd74; else if (w1_[4]) q2 <= w2_;
assign o = {w0_, w1_, w2_, q2}; assign p = {1'b0, k1, ff1, fe1};
endmodule
