module t(input clk, input [15:0] a, b, output [31:0] x, y, output [47:0] z, w); assign x = a * b; assign y = a * b >> 16; assign z = a * b * a; assign w = 48'(a * b) << 4; endmodule
