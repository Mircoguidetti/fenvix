module t(input [0:127] s, input [3:0] i, output [7:0] y); assign y = s[{i,3'b0} +: 8] ^ s[8*(15-i) +: 8]; endmodule
