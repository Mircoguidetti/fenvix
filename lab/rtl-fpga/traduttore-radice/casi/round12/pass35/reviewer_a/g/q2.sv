module t(input [31:0] v, input signed [3:0] n, output [3:0] y); assign y=v[n-1+:4]; endmodule
