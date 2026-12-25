module t(input clk, input signed [11:0] x, output signed [7:0] y, output [7:0] z); assign y = (x + 12'sd8) >>> 4; assign z = (x[11:0] + 8) / 16; endmodule
