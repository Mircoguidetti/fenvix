module t(input clk, input [63:0] a, output [9:0] y3); wire [9:0] C; wire [9:0] D = $signed(C) >>> 2; assign C = {a[3:0], D[7:2]}; assign y3 = C; endmodule
