module t(input [32:1] v, input [3:0] n, output [3:0] y); assign y=v[n-1+:4]; endmodule
