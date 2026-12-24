//C clk=2,clk2=10@3

module g7_90(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [11:0] o);
 reg [3:0] q1 = 0; always @(posedge clk2 or posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 0; else if (d[0]) q1 <= q1 ^ e; else q1[1:0] <= e;
 reg [3:0] q2; always @(edge clk) q2 = (d & q1);
 reg [3:0] q3 = 0; always @(posedge clk2 iff ~sel or negedge rst_n) if (!rst_n) q3 <= q2; else q3 <= q2;
 assign o = {q1, q2, q3};
endmodule
