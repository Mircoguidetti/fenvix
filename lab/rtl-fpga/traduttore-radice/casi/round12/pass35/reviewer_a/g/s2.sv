module t(input [31:2] v, input [1:0] s, output [1:0] y); assign y=v[s*1+:2]; endmodule
