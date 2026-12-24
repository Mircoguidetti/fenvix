//C clk=2,clk2=6@2

module g7_215(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [12:0] o);
 reg [3:0] q1 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= (d | d); else q1 <= q1 - d;
 reg [3:0] q2 = 0; always @(posedge clk or negedge clk2 iff (e[1] | en)) if (~sel) q2 = d;
 wire g3 = clk & en;
 reg [3:0] q4 = 0; always @(edge clk or negedge rst_n) if (!rst_n) q4 = 0; else if (~e[1]) q4 = (q2 ^ e);
 assign o = {q1, q2, g3, q4};
endmodule
