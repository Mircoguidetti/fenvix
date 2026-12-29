module t(input clk, input [3:0] a, b, input [0:11] v, output y, z); assign y = v[a+b]; assign z = v[4'd11 - a]; endmodule
