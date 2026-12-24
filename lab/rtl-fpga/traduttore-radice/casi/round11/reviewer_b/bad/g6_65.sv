//C clk=2
module g6_65(input clk, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [3:0] d, input [3:0] e, output [23:0] o);
 reg g1l; always @* if (!clk) g1l = (sel | e[1]); wire g1 = clk & g1l;
 reg [3:0] q2;
 always @(posedge clk iff e[1]) q2[1:0] <= q2[1:0] + e;
 always @(posedge clk or negedge rst_n) if (!rst_n) q2[3:2] <= 0; else q2[3:2] <= q2[3:2] + ({a, e[3:3]} ^ e);
 reg [3:0] m3 [0:3];
 always @(posedge clk) m3[a[1:0]] <= (q2 & q2);
 always @(posedge clk iff sel) begin if (en) m3[b[1:0]][1:0] <= (e ^ d); if (d[0]) m3[b[1:0]][3:2] <= q2; end
 reg [3:0] r6; always @(posedge clk iff (sel | en)) r6 <= m3[d[1:0]];
 wire [3:0] r7 = m3[a[1:0]];
 reg [3:0] q8;
 always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 3; else if (a[2]) q8 <= (d ^ q2);
 reg [3:0] m9 [0:1];
 always @(posedge clk iff d[0]) begin if (a[2]) m9[b[1]][1:0] <= q8; if (e[1]) m9[b[1]][3:2] <= r6; end
 reg [3:0] r11; always @(posedge clk) r11 <= m9[a[0]];
 wire [3:0] r12 = m9[a[0]];
 assign o = {q2, r6, r7, q8, r11, r12};
endmodule
