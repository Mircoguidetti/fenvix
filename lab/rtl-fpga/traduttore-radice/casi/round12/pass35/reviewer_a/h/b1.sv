module t(input [3:0] a, b, c, output reg [3:0] y); reg [3:0] m [0:1]; function [3:0] f(input [3:0] x); f = x ^ m[1]; endfunction always @* begin m[0]=a; y=f(b); end always @* m[1]=c; endmodule
