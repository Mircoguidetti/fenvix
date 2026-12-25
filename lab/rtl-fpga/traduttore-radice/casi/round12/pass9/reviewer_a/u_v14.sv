module t(input clk, input [63:0] a, output [9:0] y3); wire [9:0] C; assign C = a[9:0] ^ (C >> 4); assign y3 = C; endmodule
