module c_wor(input clk, input [3:0] a, b, output [3:0] y); wor [3:0] w; assign w = a; assign w = b & 4'h3; assign y = ~w; endmodule
