module t(input [0:127] s, input [3:0] i, output [7:0] y); assign y = s[i*8 +: 8]; endmodule
