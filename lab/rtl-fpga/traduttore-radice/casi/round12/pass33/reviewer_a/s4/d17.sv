module t(input clk, input [3:0] a, b, input [0:15][2:0] v, output [2:0] y, z); assign y = v[a-b]; assign z = v[~a]; endmodule
