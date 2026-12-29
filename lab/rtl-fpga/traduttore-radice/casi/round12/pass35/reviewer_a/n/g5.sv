module t(input [31:0] v, input signed [2:0] i, output [7:0] y); assign y=v[i*4 +: 8]; endmodule
