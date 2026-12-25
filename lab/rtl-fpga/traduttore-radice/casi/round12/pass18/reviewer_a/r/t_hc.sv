module t_hc(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 0, k5 = 32'hffffffff; assign o = k5[k1 - 1 -: 4] + 3; endmodule
