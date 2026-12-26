module t(input clk, input [2:0] n, input [0:15] v, output y); assign y = v[~n]; endmodule
