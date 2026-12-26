module t13(input clk, input [7:0] a, output wire [7:0] y); wire [7:0] b = a[0] ? 8'bz : a; assign y = b; endmodule
