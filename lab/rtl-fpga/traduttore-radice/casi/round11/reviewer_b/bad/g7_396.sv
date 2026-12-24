//C clk=2

module g7_396(input clk, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [19:0] o);
 reg [3:0] q1; always @(posedge clk) q1 <= q1 + (e ^ e);
 reg [3:0] q2; always @(posedge clk) if (sel) q2 = q2 - (e ^ d); else q2[1:0] = d;
 reg [3:0] q3 = 9; always @(posedge clk iff d[3] or en) q3 <= q3 - q2;
 wire w4 = ~sel | (d[3] & e[1]);
 reg [3:0] m5 [0:3]; always @(negedge clk iff sel) if (~sel) m5[q3[1:0]] <= q2; wire [3:0] x6 = m5[q1[1:0]];
 reg l7; always @* if (!clk) l7 = en;
 reg f8; always @(negedge d[0]) f8 <= (e[1] ^ w4);
 wire w9 = ~w4 | ~l7;
 assign o = {q1, q2, q3, w4, x6, l7, f8, w9};
endmodule
