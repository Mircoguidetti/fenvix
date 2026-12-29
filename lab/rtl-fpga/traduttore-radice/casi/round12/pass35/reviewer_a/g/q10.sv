module t(input [31:0] v, input int k, output [3:0] y); assign y=v[k+:4]; endmodule
