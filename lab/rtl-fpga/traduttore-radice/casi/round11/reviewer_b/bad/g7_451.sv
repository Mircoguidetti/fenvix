//C clk=2,clk2=6@1
module Uu3(input c, input x, input y, output reg z); /*verilator no_inline_module*/ reg t; always @(posedge c iff x) t <= ~t; always @(posedge t or negedge y) if (!y) z <= 0; else z <= ~z; endmodule
module g7_451(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [19:0] o);
 reg [3:0] q1 = 9; always @(edge d[0] or en) q1 = (e[1] ? e : e);
 reg [3:0] q2 = 0; always @(posedge clk2 iff sel or negedge rst_n) if (!rst_n) q2 = q1; else q2 = q1;
 wire u3; Uu3 i_u3(clk, ~e[1], ~en, u3);
 reg [3:0] q4 = 0; always @(posedge clk or posedge clk2 iff u3 or negedge rst_n) if (!rst_n) q4 = 4'd6; else if (e[1]) q4 = (d | d);
 wire w5 = (u3 & d[3]) & en;
 reg f6; always @(negedge clk2) f6 <= ~sel;
 wire g7 = clk & ~e[1];
 reg [3:0] q8 = 9; always @(negedge f6) if (~f6) q8 = (q4 ^ q1);
 assign o = {q1, q2, u3, q4, w5, f6, g7, q8};
endmodule
