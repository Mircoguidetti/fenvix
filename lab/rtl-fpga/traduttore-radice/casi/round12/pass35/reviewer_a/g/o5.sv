module t(input [0:31] v, input [2:0] s, output y); assign y=v[{s,2'b00}+s]; endmodule
