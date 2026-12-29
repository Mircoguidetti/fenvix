module t(input clk, input [3:0] a, b, input s, input [0:15] v, output y, z); assign y = v[s ? a+b : a-b]; assign z = v[{a[1:0]+b[1:0], a[3:2]}]; endmodule
