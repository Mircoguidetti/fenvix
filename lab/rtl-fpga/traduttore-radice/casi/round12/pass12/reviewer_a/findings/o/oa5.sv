module oa5(input clk, input [15:0] x, output reg [31:0] y);
 reg signed [15:0] d [0:7]; reg signed [31:0] acc; integer i; wire signed [15:0] h [0:7]; assign h[0] = -3; assign h[1] = 12; assign h[2] = 40; assign h[3] = 77; assign h[4] = 77; assign h[5] = 40; assign h[6] = 12; assign h[7] = -3;
 always @(posedge clk) begin d[0] <= x; for (i = 1; i < 8; i = i + 1) d[i] <= d[i-1]; acc = 0; for (i = 0; i < 8; i = i + 1) acc = acc + d[i] * h[i]; y <= acc >>> 7; end
endmodule
