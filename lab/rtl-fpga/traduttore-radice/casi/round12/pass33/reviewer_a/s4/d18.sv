module t(input clk, input [3:0] a, b, input [1:16] v, output y, z, input [3:0] c); assign y = v[a+b]; assign z = v[c ^ (c+4'd1)]; endmodule
