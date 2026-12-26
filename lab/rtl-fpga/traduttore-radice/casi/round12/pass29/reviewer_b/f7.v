module f7a (input clk, input [3:0] a, output reg [7:0] q); always @(posedge clk) q <= f(a); function [4:0] f; input [3:0] x; f[3:0] = x; endfunction endmodule
module f7b (input clk, input [3:0] a, output reg [7:0] q); always @(posedge clk) q <= f(a); function [7:0] f; input [3:0] x; begin if (x[0]) f[3:0] = x; f[7:4] = x; end endfunction endmodule
module f7c (input clk, input [3:0] a, output [7:0] q); assign q = f(a); function [7:0] f; input [3:0] x; begin f[2:0] = x; f[7:4] = x; end endfunction endmodule
module f7d (input clk, input [2:0] s, input [3:0] a, output reg [4:0] q); always @(posedge clk) q <= f(a, s); function [4:0] f; input [3:0] x; input [2:0] s; begin f = 0; f[s] = x[0]; f[3:2] = x; end endfunction endmodule
module f7e (input clk, input [2:0] a, output reg [7:0] q); always @(posedge clk) q <= f(a) + 1; function [2:0] f; input [2:0] x; case (x) 0: f = 1; 1: f = 3; 5: f = 7; default: begin f[0] = x[1]; f[2:1] = x[1:0]; end endcase endfunction endmodule
