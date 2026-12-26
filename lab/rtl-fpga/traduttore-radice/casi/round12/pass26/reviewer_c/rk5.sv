module rk5(input clk, input [3:0] v, u, input s, output logic o1); wire z = 0; wire [3:0] w; assign w = v & u; assign o1 = 8'hx1 == w; endmodule
