module t(input clk, input [3:0] a, b, input [0:15] v, output y, z, x); assign y = v[a+b]; assign z = v[a*b]; assign x = v[(a+b)>>1]; endmodule
