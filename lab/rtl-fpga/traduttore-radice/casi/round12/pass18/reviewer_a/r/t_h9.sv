module t_h9(input clk, input [7:0] a, output [15:0] o); parameter N = 28; assign o = {24'd0, a}[4 +: 4]; endmodule
