module t(input [15:-16] v, input signed [2:0] i, output [3:0] y); assign y=v[i*6'sd4 +: 4]; endmodule
