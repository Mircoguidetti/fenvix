//C clk=2,clk2=2
module g6_66(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [7:0] d, input [7:0] e, output [24:0] o);
 reg g1l; always @* if (!clk) g1l = ~d[0]; wire g1 = clk & g1l;
 reg v2 = 0; always @(posedge clk) v2 <= ~v2;
 reg [7:0] m3 [0:3];
 always @(posedge g1) if (~sel) m3[b[1:0]] <= {a, e[7:3]};
 always @(posedge clk) for (int i5 = 0; i5 < 4; i5++) if (e[i5]) m3[a[1:0]][2*i5 +: 2] <= {a, e[7:3]} >> i5;
 always @(posedge clk) m3[b[1:0]] <= (d ^ e);
 wire [7:0] r7 = m3[b[1:0]];
 reg [7:0] r8; always @* if (!clk) r8 = m3[e[1:0]];
 reg [7:0] q9;
 always @(posedge clk2) if (a[2]) q9 <= q9 + d;
 assign o = {v2, r7, r8, q9};
endmodule
