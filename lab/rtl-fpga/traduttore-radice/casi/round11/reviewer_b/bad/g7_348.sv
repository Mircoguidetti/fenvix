//C clk=2

module g7_348(input clk, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [8:0] o);
 reg f1; always @(posedge clk, posedge d[3]) if (d[3]) f1 = 0; else f1 = (sel ^ en);
 reg [3:0] q2 = 0; always @(posedge clk) if (f1) q2 <= e; else q2[1:0] <= (d ^ e);
 reg f3; always @(posedge clk iff sel) f3 <= en;
 wire g4 = clk & ~en;
 wire w5 = (f1 | en) | ~d[3];
 reg f6 = 1; always @(edge clk or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= ~e[1];
 assign o = {f1, q2, f3, g4, w5, f6};
endmodule
