module t(input [32:1] v, input [1:0] i, output [7:0] y); assign y=v[i*7 +: 8]; endmodule
