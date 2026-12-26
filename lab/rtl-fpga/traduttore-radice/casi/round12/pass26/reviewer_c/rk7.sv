module rk7(input clk, input [3:0] v, u, input s, output logic o1); wire z = 0; wire [3:0] w; assign w = v & {4{~z}}; assign o1 = (8'd3 / 8'd0) == w; endmodule
