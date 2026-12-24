//C clk=2,clk2=2
module g6_109(input clk, input clk2, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [35:0] o);
 reg g1l; always @* if (!clk) g1l = d[0]; wire g1 = clk & g1l;
 reg [5:0] m2 [0:1];
 always @(posedge clk iff (e[1] | d[0])) for (int i3 = 0; i3 < 2; i3++) if (d[i3 % 6]) m2[i3] <= ({a, e[5:3]} + d) + i3;
 always @(posedge clk iff ~a[2]) begin if (~sel) m2[a[0]][2:0] <= d; if ((e[1] ^ a[2])) m2[a[0]][5:3] <= (e - e); end
 reg [5:0] r5; always @(posedge clk) r5 <= m2[b[1]];
 reg [5:0] r6; always @* if (!clk) r6 = m2[en];
 reg [5:0] m7 [0:1][0:1];
 always @(posedge clk iff d[0]) if (a[2]) m7[en][sel] <= e;
 always @(posedge g1) if (~a[2]) m7[a[0]][d[0]] <= ({a, e[5:3]} & {a, e[5:3]});
 always @(posedge clk2) for (int i10 = 0; i10 < 3; i10++) if (e[i10]) m7[en][en][2*i10 +: 2] <= ({a, e[5:3]} + d) >> i10;
 reg [5:0] r11; always @* if (!clk) r11 = m7[a[0]][e[1]];
 reg [5:0] q12;
 always @(posedge g1 or negedge rst_n) if (!rst_n) q12 <= 1; else q12 <= q12 + (e & r11);
 reg [5:0] m13 [0:7];
 always @(posedge clk2) if (d[0]) m13[a[2:0]] <= r11;
 always @(posedge g1) if (~d[0]) m13[d[2:0]] <= (r6 - e);
 wire [5:0] r16 = m13[a[2:0]];
 reg [5:0] r17; always @(posedge clk) r17 <= m13[e[2:0]];
 assign o = {r5, r6, r11, q12, r16, r17};
endmodule
