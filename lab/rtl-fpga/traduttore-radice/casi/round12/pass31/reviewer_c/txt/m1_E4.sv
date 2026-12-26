module t(input clk, input [2:0] n, input [8:1] v, output y); assign y = v[~n]; endmodule
