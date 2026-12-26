module rk6(input clk, input [3:0] v, u, input s, output logic o1); wire z = 0; wire [3:0] w; assign w = v & {4{~z}}; assign o1 = 8'hx1 == {4'b0, w}; endmodule
