module t(input clk, input [63:0] a, output [7:0] y2); wire [7:0] s; assign s = { $signed(-{2'b0, s[1:0]}) >>> 2, s[7:6], a[1:0] }; assign y2 = s; endmodule
