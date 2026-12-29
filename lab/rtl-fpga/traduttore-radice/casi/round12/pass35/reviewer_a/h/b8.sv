module t(input [3:0] a, b, c, input i, output reg [3:0] y); wire [3:0] n=a; function [3:0] f(input [3:0] x); f = x ^ n; endfunction always @* begin : q reg [3:0] n; n=c; y=f(n); end endmodule
