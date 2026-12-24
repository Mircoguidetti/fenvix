//C clk=2,clk2=6@2
module g6_111(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [16:0] o);
 reg v1 = 0; always @(posedge clk) v1 <= ~v1;
 reg [7:0] q2;
 always @(posedge clk2) if (~a[2]) q2[3:0] <= {a, e[7:3]};
 always @(posedge v1) q2[7:4] <= (e - e);
 always @(negedge clk or negedge rst_n) if (!rst_n) q2[7:4] <= 1; else q2[7:4] <= d;
 reg [7:0] m3 [0:4][0:1];
 always @(posedge clk) for (int i4 = 0; i4 < 4; i4++) if (d[i4]) m3[1][a[2]][2*i4 +: 2] <= ({a, e[7:3]} & d) >> i4;
 always @(posedge clk) if (v1) m3[(a[2:0] % 5)][sel] <= {a, e[7:3]};
 always @(posedge clk) if (~a[2]) m3[(e[2:0] % 5)][en] <= (e & d);
 reg [7:0] r7; always @(posedge v1) r7 <= m3[e[2:0]][d[0]];
 assign o = {v1, q2, r7};
endmodule
