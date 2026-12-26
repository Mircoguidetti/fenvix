//C clk=4@0 rst
module M2 #(parameter A = 2, D = 4)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [D-1:0]; 
  always_ff @(posedge wk) if (we) begin if (|be) m[wa][wd[1:0]*4 +: 4] <= wd[3:0]; end
  
  always_ff @(negedge rk) if (re) rd <= m[ra]; assign pk = m[2];
endmodule
module M3 #(parameter A = 4, D = 16)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [0:D-1]; initial for (int i = 0; i < 16; i++) m[i] = 16'(i * 7067);
  always_ff @(posedge wk) if (we) begin if (be[0]) m[wa] <= wd; end
  always @(negedge rk) if (re && ra != wa) m[ra] <= wd ^ m[wa];
  always_latch if (!rk) rd = m[ra]; assign pk = m[2];
endmodule
module Af3 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; endmodule
module K4(input ck, input e, input te, output g); logic l; always_latch if (!ck) l = e | te; assign g = ck & l; endmodule
module K6 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1612000171(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [127:0] o, output [3:0] p); wire rst_n = ~rst;
logic [3:0] dp0, dn0, dm0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dp0 <= 0; else {dp0, dm0} <= ((en | a[6]) ? a : b); always_ff @(negedge clk) dn0 <= dm0; wire [3:0] dd0 = clk ? dp0 : dn0;
logic [3:0] ds0; always_ff @(posedge clk) ds0 <= dd0;
wire [7:0] w0_ = {dd0, ds0};
logic [7:0] q1; always_ff @(posedge clk) q1 <= {q1[2:0], w0_[7:4]};
wire [15:0] m2, m2_p; M2 m2_i(.wk(clk), .rk(clk), .we(a[6]), .re(f), .be({en, f}), .wa((w0_ & a)), .ra((a + w0_)), .wd({(b | a), b}), .rd(m2), .pk(m2_p));
wire [7:0] m2_l = m2[7:0], m2_h = m2[15:8], m2_k = m2_p[7:0] ^ m2_p[15:8];
wire [7:0] w1_ = m2_k;
wire [15:0] m3, m3_p; M3 m3_i(.wk(clk), .rk(clk), .we(f), .re(f), .be({w0_[4], f}), .wa((m2_k & m2_l)), .ra((b + w0_)), .wd({(m2_l + 8'd59), (m2_h + b)}), .rd(m3), .pk(m3_p));
wire [7:0] m3_l = m3[7:0], m3_h = m3[15:8], m3_k = m3_p[7:0] ^ m3_p[15:8];
wire [7:0] w2_ = m3_k;
wire [7:0] fq3; wire ff3, fe3; Af3 fi3(.wc(clk), .rc(clk), .rn(rst_n), .wr(f), .rd(en), .d(w2_), .q(fq3), .full(ff3), .empty(fe3));
wire [7:0] w3_ = fq3;
wire k4; K4 k4_i(.ck(clk), .e(f), .te(1'b0), .g(k4));
logic [0:1][7:0] g5_q;
for (genvar g = 0; g < 2; g++) begin : g5 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge clk or negedge rst_n) if (!rst_n) g5_q[g] <= 8'(g * 7); else if (fe3) g5_q[g] <= (g > 0 ? g5_q[(g + 1) % 2] : w2_) + t; end
  else begin : o always_ff @(negedge clk) g5_q[g] <= (g > 0 ? g5_q[(g + 1) % 2] : w2_) ^ t; end
  assign t = g5_q[g] >> 1; end
wire [7:0] w4_ = g5[1].t;
wire k6; K6 #(2) k6_i(.ck(clk), .an(rst_n), .rn(k6));
logic [7:0] q7; always_ff @(negedge k4 or negedge rst_n) if (!rst_n) q7 <= 8'd43; else if (f) q7 <= b;
assign o = {w0_, q1, m2_l, m2_h, m2_k, w1_, m3_l, m3_h, m3_k, w2_, w3_, g5_q[0], g5_q[1], g5[1].t, w4_, q7}; assign p = {1'b0, ff3, fe3, k6};
endmodule
