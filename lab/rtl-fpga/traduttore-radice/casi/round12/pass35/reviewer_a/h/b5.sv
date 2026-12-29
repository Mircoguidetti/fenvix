module t(input [3:0] a, b, c, input i, output reg [3:0] y); wire [7:0] m={a,c}; function [3:0] f(input [3:0] x); f = x ^ m[7:4]; endfunction always @* y=f(m[3:0]); endmodule
