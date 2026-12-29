module t(input [3:0] a, b, c, input i, output reg [3:0] y); reg [3:0] n; function [3:0] f(input [3:0] x); f = x ^ n; endfunction always @* begin if (i) n=a; y=f(b); if (!i) n=c; end endmodule
