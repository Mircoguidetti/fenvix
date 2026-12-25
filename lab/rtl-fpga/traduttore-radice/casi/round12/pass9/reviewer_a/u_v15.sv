module t(input clk, input [63:0] a, input signed [15:0] s, output [15:0] y, output [7:0] z); wire [15:0] C; assign C = {s[3:0], 12'(($signed(C) >>> 4))}; assign y = C; assign z = C[15:8]; endmodule
