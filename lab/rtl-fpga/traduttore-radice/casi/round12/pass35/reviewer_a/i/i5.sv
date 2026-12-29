module t(input clk, input [2:0] n, input [2:0] k, input [9:0] d, output y); wire [9:2] v=d; m u(v[n+k],y); endmodule
module m(input a, output b); assign b=a; endmodule
