module t_ta6(input clk, input [3:0] a, b, output [3:0] o); wire [3:0] w; assign w[2:0] = a; assign w[3:1] = b; assign o = w; endmodule
