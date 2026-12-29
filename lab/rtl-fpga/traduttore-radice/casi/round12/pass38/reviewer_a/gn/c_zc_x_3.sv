//C clk=2
module sc_zc_x_3 #(parameter logic [3:0] C = 4'h0)(input clk, c, input [7:0] a, input [2:0] i, input [3:0] P, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2, output logic [7:0] y3, output logic [7:0] y4, output logic [7:0] y5, output logic [7:0] y6, output logic [7:0] y7, output logic [7:0] y8, output logic [7:0] y9);
 localparam int S = 3; wire [3:0] st = 4'd5; wire [2:0] z = 0; logic [2:0] zb = 0; wire [3:0] C1 = C; logic [7:0] q; always_ff @(posedge clk) q <= a ^ q; localparam logic [3:0] arr [2] = '{C, ~C};
 always_latch if (c) y0 = (z + (c && a[0])) < (C >> 1);
 always_latch if (c) y1 = C[4] ^ ((^a + P) << z);
 always_latch if (c) y2 = P[5 +: 1] > q[0];
 always_latch if (c) y3 = (st[0] ? ^a : st) !== C[4 +: 3];
 always_comb y4 = (^a | P) <= C[5];
 always_comb y5 = -C[3] === ((st[0] ? c : z) * 1);
 always_latch if (c) y6 = C[S +: 7] == ((c && a[0]) << z);
 always_ff @(posedge clk) y7 <= (C[8:2] > (c ? (zb ^ (a == 3)) : ((c && a[0]) & a))) && c;
 always_ff @(posedge clk) if (~(C >> 1) === ((P + !c) * 1)) y8 <= a; else y8 <= q;
 always_comb if ((st[S +: 20] != (c ? q[0] : (a[i] * 1))) && &a) y9 = i; else y9 = a;
endmodule
module c_zc_x_3(input clk, c, input [7:0] a, input [2:0] i, output [7:0] o0_0, output [7:0] o0_1, output [7:0] o0_2, output [7:0] o0_3, output [7:0] o0_4, output [7:0] o0_5, output [7:0] o0_6, output [7:0] o0_7, output [7:0] o0_8, output [7:0] o0_9, output [7:0] o1_0, output [7:0] o1_1, output [7:0] o1_2, output [7:0] o1_3, output [7:0] o1_4, output [7:0] o1_5, output [7:0] o1_6, output [7:0] o1_7, output [7:0] o1_8, output [7:0] o1_9);
 sc_zc_x_3 #(4'hf) u0(clk, c, a, i, 4'h9, o0_0, o0_1, o0_2, o0_3, o0_4, o0_5, o0_6, o0_7, o0_8, o0_9);
 sc_zc_x_3 #(4'h0) u1(clk, c, a, i, '0, o1_0, o1_1, o1_2, o1_3, o1_4, o1_5, o1_6, o1_7, o1_8, o1_9);
endmodule
