module t(input [127:0] s, input [3:0] i, output [7:0] y); assign y = s[127-8*i -: 8]; endmodule
