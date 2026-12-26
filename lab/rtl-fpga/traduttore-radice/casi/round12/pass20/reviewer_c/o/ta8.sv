module t_ta8(input clk, input [3:0] a, b, output [3:0] o); for (genvar g=0; g<2; g++) assign o = g ? a : b; endmodule
