//C clk=2,clk2=10@3
module g6_104(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [40:0] o);
 reg g1l; always @* if (!clk) g1l = d[0]; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg [7:0] m3 [0:1];
 always @(posedge clk) if (v2) m3[en] <= e;
 always @(posedge g1) if (a[2]) m3[a[0]] <= (d - d);
 always @(posedge v2) for (int i6 = 0; i6 < 2; i6++) if (d[i6 % 8]) m3[i6] <= {a, e[7:3]} + i6;
 reg [7:0] r7; always @(posedge clk) r7 <= m3[b[1]];
 reg [7:0] m8 [0:3];
 always @(posedge g1) if (a[2]) m8[b[1:0]] <= ({a, e[7:3]} & e);
 always @(posedge g1) begin if (a[2]) m8[d[1:0]][3:0] <= e; if ((sel | d[0])) m8[d[1:0]][7:4] <= r7; end
 reg [7:0] r11; always @(posedge clk) r11 <= m8[a[1:0]];
 reg [7:0] r12; always @(posedge clk2) r12 <= m8[d[1:0]];
 reg [7:0] q13;
 always @(posedge clk) if ((sel | e[1])) q13 <= {a, e[7:3]};
 reg [7:0] q14;
 always @(posedge g1) if (a[2]) q14 <= r7;
 always @(posedge clk) if (v2) q14[3] <= (r12 & {a, e[7:3]});
 assign o = {v2, r7, r11, r12, q13, q14};
endmodule
