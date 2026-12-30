module r02(input [7:0] a, b, output reg [7:0] y); function [7:0] f(input [7:0] x); f = x + b; endfunction always @* y = f(a); endmodule
