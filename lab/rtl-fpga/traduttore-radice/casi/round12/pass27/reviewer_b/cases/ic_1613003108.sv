//C clk=4@0 rst
module K1(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module Af3 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; endmodule
module M4 #(parameter A = 3, D = 6)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [D-1:0]; initial for (int i = 0; i < 6; i++) m[i] = 16'(i * 271);
  always_ff @(posedge wk) if (we) begin if (be[0]) m[wa] <= wd; end
  always @(negedge rk) if (re && ra != wa) m[ra] <= wd ^ m[wa];
  logic [A-1:0] r_; always_ff @(posedge rk) r_ <= ra; assign rd = m[r_]; assign pk = m[1];
endmodule
module case_1613003108(input clk, input rst, input en, input f, input [7:0] a, input [7:0] b, output [95:0] o, output [2:0] p); wire rst_n = ~rst;
logic [7:0] la0 [0:3]; logic [1:0] lw0; logic [7:0] ld0; logic le0; always_ff @(posedge clk) begin lw0 <= 2'((b + b)); ld0 <= b; le0 <= f; end for (genvar g = 0; g < 4; g++) begin : lg0 wire ws = le0 & (lw0 == g) & ~clk; always_latch if (ws) la0[g] <= ld0; end
wire [7:0] w0_ = (la0[2'(a)] ^ la0[2]);
wire [7:0] k1; K1 k1_i(clk, clk, rst_n, {b[1:0], b[7:4]}, k1);
wire [7:0] w1_ = k1;
logic [7:0] sr2, so2; logic [2:0] sc2; logic sm2, sk2; wire se2 = !en; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin sk2 <= 0; sc2 <= 0; end else if (se2) begin sk2 <= ~sk2; if (sk2) sc2 <= sc2 + 1; end always_ff @(posedge sk2) sr2 <= {sr2[6:0], sm2}; always_ff @(negedge sk2 or negedge rst_n) if (!rst_n) so2 <= 8'hA5; else so2 <= sc2 == 7 ? ((en ^ w1_[4]) ? a : b) : so2 << 1; assign sm2 = so2[7];
wire [7:0] w2_ = sr2;
logic [7:0] q2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd66; else if (!en) q2 <= q2;
wire [7:0] fq3; wire ff3, fe3; Af3 fi3(.wc(clk), .rc(clk), .rn(rst_n), .wr((f | a[0])), .rd(f), .d((en ? w0_ : q2)), .q(fq3), .full(ff3), .empty(fe3));
wire [7:0] w3_ = fq3;
logic [7:0] q3; always_ff @(posedge clk) if (a[2]) q3 <= ((fe3 | w2_[5]) ? q3 : w0_);
wire [15:0] m4, m4_p; M4 m4_i(.wk(clk), .rk(clk), .we(k1[4]), .re(!fe3), .be({(f & q2[0]), (ff3 ^ q3[3])}), .wa(w0_), .ra((w3_ ^ k1)), .wd({(w0_ - k1), w3_}), .rd(m4), .pk(m4_p));
wire [7:0] m4_l = m4[7:0], m4_h = m4[15:8], m4_k = m4_p[7:0] ^ m4_p[15:8];
wire [7:0] w4_ = m4_k;
logic [7:0] q5; always_ff @(negedge clk or negedge rst_n) if (!rst_n) q5 <= 8'd30; else if (w4_[3]) q5 <= q5;
assign o = {w0_, k1, w1_, w2_, q2, w3_, q3, m4_l, m4_h, m4_k, w4_, q5}; assign p = {1'b0, ff3, fe3};
endmodule
