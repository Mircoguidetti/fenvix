//C clk=4@0,ck=4@1 rst
module Af0 #(parameter A = 3, W = 8)(input wc, rc, rn, wr, rd, input [W-1:0] d, output [W-1:0] q, output logic full, empty);
  logic [W-1:0] m [0:(1<<A)-1]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2; function automatic logic [A:0] gray(input logic [A:0] x); gray = x ^ (x >> 1); endfunction
  wire [A:0] wn = wb + (A+1)'(wr & !full), rm = rb + (A+1)'(rd & !empty);
  always_ff @(posedge wc or negedge rn) if (!rn) {wb, wg, full} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {~r2[A:A-1], r2[A-2:0]}; end
  always_ff @(posedge rc or negedge rn) if (!rn) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rm; rg <= gray(rm); empty <= gray(rm) == w2; end
  always_ff @(posedge wc or negedge rn) if (!rn) {r2, r1} <= '0; else {r2, r1} <= {r1, rg}; always_ff @(posedge rc or negedge rn) if (!rn) {w2, w1} <= '0; else {w2, w1} <= {w1, wg};
  always_ff @(posedge wc) if (wr & !full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; endmodule
module K1 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module M2 #(parameter A = 3, D = 6)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [0:D-1]; 
  always_ff @(posedge wk) if (we) begin if (be[1]) m[wa][15:8] <= wd[15:8]; if (be[0]) m[wa][7:0] <= wd[7:0]; end
  always @(negedge rk) if (re && ra != wa) m[ra] <= wd ^ m[wa];
  assign rd = m[ra]; assign pk = m[1];
endmodule
module case_1613004084(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [135:0] o, output [4:0] p); wire rst_n = ~rst;
wire [7:0] fq0; wire ff0, fe0; Af0 fi0(.wc(clk), .rc(ck), .rn(rst_n), .wr((en ^ a[7])), .rd(b[2]), .d(a), .q(fq0), .full(ff0), .empty(fe0));
wire [7:0] w0_ = fq0;
wire k1; K1 #(2) k1_i(.ck(ck), .an(rst_n), .rn(k1));
wire [15:0] m2, m2_p; M2 m2_i(.wk(ck), .rk(ck), .we(!ff0), .re(en), .be({k1, (ff0 ^ b[1])}), .wa((a & w0_)), .ra((a ^ b)), .wd({a, {a[2:0], a[7:4]}}), .rd(m2), .pk(m2_p));
wire [7:0] m2_l = m2[7:0], m2_h = m2[15:8], m2_k = m2_p[7:0] ^ m2_p[15:8];
wire [7:0] w1_ = m2_k;
logic [0:2][7:0] g3_q; wire [2:0] g3_k = {clk, clk, ck};
for (genvar g = 0; g < 3; g++) begin : g3 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge g3_k[g] or negedge rst_n) if (!rst_n) g3_q[g] <= 8'(g * 7); else if ((k1 ^ m2_k[5])) g3_q[g] <= m2_k + t; end
  else begin : o always_ff @(negedge g3_k[g]) g3_q[g] <= m2_k ^ t; end
  always_comb t = (w1_ ^ 8'd103) + 8'(g); end
wire [7:0] w2_ = g3[2].t;
logic [7:0] q4; always_ff @(posedge ck or negedge rst_n) if (!rst_n) q4 <= 8'd9; else q4 <= (w2_ ^ g3_q[1]);
logic [7:0] q5; always_ff @(posedge ck) q5 <= (q5 - g3_q[1]);
wire [7:0] w3_ = q5;
logic [7:0] u24; wire us4 = q5[4]; always @(posedge ck or posedge us4) if (us4) u24 <= b; else if (!k1) u24 <= 8'd35; else u24 <= (q5 | w1_);
wire [7:0] w4_ = u24;
logic [7:0] q6 = 8'd100; always_ff @(negedge ck) q6 <= w2_;
logic pt5; logic [2:0] ps5; logic [7:0] ph5, pq5; wire pv5 = fe0; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {pt5, ph5} <= 0; else if (pv5) begin pt5 <= ~pt5; ph5 <= (g3_q[1] + g3_q[1]); end always_ff @(posedge ck or negedge rst_n) if (!rst_n) ps5 <= 0; else ps5 <= {ps5[1:0], pt5}; wire pe5 = ps5[2] ^ ps5[1]; always_ff @(posedge ck) if (pe5) pq5 <= ph5;
wire [7:0] w5_ = pq5;
logic [7:0] q7; always_ff @(negedge ck or negedge k1) if (!k1) q7 <= 8'd110; else q7 <= (q7 ^ m2_h);
assign o = {w0_, m2_l, m2_h, m2_k, w1_, g3_q[0], g3_q[1], g3_q[2], g3[2].t, w2_, q4, q5, w3_, w4_, q6, w5_, q7}; assign p = {1'b0, ff0, fe0, k1, pe5};
endmodule
