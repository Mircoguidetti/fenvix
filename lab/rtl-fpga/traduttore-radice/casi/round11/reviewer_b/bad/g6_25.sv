//C clk=2
module g6_25(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [5:0] d, input [5:0] e, output [23:0] o);
 reg g1l; always @* if (!clk) g1l = ~e[1]; wire g1 = clk & g1l;
 reg [5:0] m2 [0:3];
 always @(posedge g1) begin if (e[1]) m2[b[1:0]][2:0] <= (e & d); if ((en | en)) m2[b[1:0]][5:3] <= {a, e[5:3]}; end
 always @(posedge g1) m2[a[1:0]] <= (d & e);
 always @(posedge g1) for (int i5 = 0; i5 < 3; i5++) if (d[i5]) m2[e[1:0]][2*i5 +: 2] <= (d - e) >> i5;
 reg [5:0] r6; always @(posedge clk) r6 <= m2[b[1:0]];
 reg [5:0] m7 [0:3][0:1];
 always @(posedge clk) if (~sel) m7[b[1:0]][e[1]] <= (r6 & r6);
 always @(posedge g1 iff e[1]) begin if (~e[1]) m7[d[1:0]][en] <= e; if ((a[2] & e[1])) m7[a[1:0]][e[1]] <= (e + d); end
 reg [5:0] r10; always @* if (!clk) r10 = m7[e[1:0]][a[2]];
 reg [5:0] r11; always @(negedge clk iff ~sel) r11 <= m7[b[1:0]][d[0]];
 reg [5:0] q12;
 always @(posedge clk iff (d[0] ^ e[1])) if (d[0]) q12[a[0] +: 2] <= ({a, e[5:3]} - e);
 always @(negedge clk) if (~sel) q12[0] <= (d + {a, e[5:3]});
 assign o = {r6, r10, r11, q12};
endmodule
