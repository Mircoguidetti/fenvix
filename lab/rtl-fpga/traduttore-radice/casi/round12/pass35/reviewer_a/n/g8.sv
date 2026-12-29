module t(input [15:-16] v, input signed [2:0] i, input signed [5:0] j, output [3:0] y); assign y=v[i*4'sd2 +: 4]; endmodule
