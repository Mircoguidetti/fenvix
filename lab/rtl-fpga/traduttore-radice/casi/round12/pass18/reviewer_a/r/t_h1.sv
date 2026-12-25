module t_h1(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 32'd64, k5 = 32'hffffffff; assign o = k5[k1 -: 18] + 3; endmodule
