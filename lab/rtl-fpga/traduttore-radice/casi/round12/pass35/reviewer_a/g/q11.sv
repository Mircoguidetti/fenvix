module t(input [31:0] v, input signed [3:0] n, output [3:0] y); function [3:0] f(input int k); f=v[k+:4]; endfunction assign y=f(n); endmodule
