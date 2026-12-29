`celldefine
`timescale 1ns/10ps
module DFFRX1(output Q, QN, input D, CK, RN); reg n; wire dD, dCK; buf (Q, n); not (QN, n); buf b1(dD, D); assign dCK = CK; always @(posedge dCK or negedge RN) if (!RN) n <= 1'b0; else n <= dD; specify specparam tpd = 0.1; (posedge CK => (Q +: D)) = (tpd, tpd); $setup(D, posedge CK, 0.05); endspecify endmodule
module NAND2(output Y, input A, B); nand #0.05 (Y, A, B); endmodule
module MX2(output Y, input A, B, S0); wire s, a, b; not (s, S0); and (a, A, s); and (b, B, S0); or (Y, a, b); endmodule
module CLKGATE(output ECK, input CK, E, SE); reg l; always @(CK or E or SE) if (!CK) l = E | SE; and (ECK, l, CK); endmodule
`endcelldefine
module t(input ck, rn, en, se, input [3:0] d, output [3:0] q, qn); wire g; CLKGATE c(.ECK(g), .CK(ck), .E(en), .SE(se)); genvar i; generate for (i=0;i<4;i=i+1) begin : b wire n, m; NAND2 a(n, d[i], q[i]); MX2 x(m, n, d[i], q[(i+1)%4]); DFFRX1 f(.Q(q[i]), .QN(qn[i]), .D(m), .CK(g), .RN(rn)); end endgenerate endmodule
