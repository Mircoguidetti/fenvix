//C clk=2
module g6_55(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [20:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [3:0] q2;
 always @(posedge clk) if (e[1]) q2 <= q2 + e;
 always @(posedge clk) if (v1) q2 <= {a, e[3:3]};
 reg [3:0] m3 [0:2];
 always @(posedge v1) m3[(e[1:0] % 3)] <= {a, e[3:3]};
 always @(posedge v1) for (int i5 = 0; i5 < 2; i5++) if (e[i5]) m3[(a[1:0] % 3)][2*i5 +: 2] <= q2 >> i5;
 always @(posedge clk) if ((d[0] & a[2])) m3[(a[1:0] % 3)] <= (q2 + e);
 wire [3:0] r7 = m3[(e[1:0] % 3)];
 reg [3:0] r8; always @(posedge v1) r8 <= m3[1];
 reg [3:0] m9 [0:2];
 always @(posedge clk) for (int i10 = 0; i10 < 3; i10++) if (d[i10 % 4]) m9[i10] <= ({a, e[3:3]} + r8) + i10;
 always @(posedge clk) for (int i11 = 0; i11 < 2; i11++) if (d[i11]) m9[(d[1:0] % 3)][2*i11 +: 2] <= (r7 - e) >> i11;
 wire [3:0] r12 = m9[a[1:0]];
 reg [3:0] r13; always @(posedge v1) r13 <= m9[2];
 assign o = {v1, q2, r7, r8, r12, r13};
endmodule
