module t(input [3:0] a, b, c, input i, output reg [3:0] y); wire [7:0] m={a,c}; function [3:0] f(input [3:0] x); f = x ^ m[7:4]; endfunction always @* y=f(b)^m[4]^m[5]^m[6]^m[7]; endmodule
