module t_h5(input clk, input [7:0] a, output [15:0] o); wire [6:0] k1 = 40, k5 = 7'h7f; assign o = k5[k1 +: 3] + 3; endmodule
