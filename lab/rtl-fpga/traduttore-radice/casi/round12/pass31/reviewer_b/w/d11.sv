module d11(input clk, input [3:0] a, output [7:0] y); logic [7:0] r; initial r[7:4] = 4'hA; assign r[3:0] = a; assign y = r; endmodule
