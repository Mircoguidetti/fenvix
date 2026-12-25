module t_li2(input clk, input [7:0] a, output [7:0] o); wire [15:0] k = 16'hffff; assign o = k[12 +: 8] ^ a; endmodule
