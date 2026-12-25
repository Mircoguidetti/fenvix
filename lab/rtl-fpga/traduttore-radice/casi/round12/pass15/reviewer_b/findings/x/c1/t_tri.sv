module t_tri(input clk, input [7:0] a, b, input ea, eb, output [7:0] y); wire [7:0] w; assign w = ea ? a : 'z; assign w = eb ? b : 'z; assign y = w; endmodule
