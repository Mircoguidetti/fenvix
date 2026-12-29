module t #(parameter K=1)(input [32:1] v, input [3:0] n, output [3:0] y); assign y=v[n-K+:4]; endmodule
