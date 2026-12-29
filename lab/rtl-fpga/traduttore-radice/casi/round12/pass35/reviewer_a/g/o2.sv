module t(input [32:1] v, input [2:0] s, output y); assign y=v[s*3+s+1]; endmodule
