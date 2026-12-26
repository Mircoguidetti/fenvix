// the missing remark of hc (a function that reads by itself another instance), next to a counter with a reset that is active when high
module leaf(input [3:0] d, output [3:0] q); assign q = d; endmodule
module ex(input clk, input rst, input [3:0] x, input [3:0] z, output reg [3:0] o, output reg [3:0] n, output [3:0] y);
 leaf a(x, ); leaf b(z, );
 function [3:0] f(input [3:0] w); f = w ^ b.q; endfunction
 always @* o = f(a.q);
 always @(posedge clk or posedge rst) if (rst) n <= 0; else n <= n + 1;
 wire t; assign t = x[0] ? z[0] : 1'bz; assign y = {3'b0, t};
endmodule
