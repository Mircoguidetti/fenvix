module t_ta9(input clk, input [3:0] a, b, output [3:0] o); for (genvar g=0; g<3; g++) assign o[g +: 2] = g ? a[1:0] : b[1:0]; endmodule
