module d1(input clk, input [3:0] a, output [7:0] y); logic [7:0] r = 8'hA5; assign r[3:0] = a; assign y = r; endmodule
