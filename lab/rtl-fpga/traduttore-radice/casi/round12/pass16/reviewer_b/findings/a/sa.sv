module t_e1(input clk, input [3:0] a, b, output reg [3:0] y); reg [3:0] t = 2; function [3:0] f(input [3:0] x); f = x + b; endfunction always @(posedge clk) y <= f(a); endmodule
module t_e2(input clk, input [3:0] a, b, output [3:0] y); function [3:0] g(input [3:0] x); g = x + b; endfunction function [3:0] f(input [3:0] x); f = g(x) ^ 1; endfunction wire [3:0] y = f(a); endmodule
module t_e3(input [3:0] a, b, output [3:0] y); wire [3:0] k = b; function [3:0] f(input [3:0] x); f = x + k; endfunction assign y = f(a) + k; endmodule
module t_e4(input clk, input [3:0] a, b, output reg [3:0] y); function [3:0] f(input [3:0] x); f = x + b; endfunction wire g = f(a) > 7; always @(posedge g) y <= y + 1; endmodule
