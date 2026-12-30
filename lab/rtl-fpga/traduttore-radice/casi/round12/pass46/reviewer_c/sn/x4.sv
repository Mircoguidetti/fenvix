module x4(input logic signed [3:0][7:0] v, input signed [7:0] a, input [1:0] i, output logic c); logic signed [3:0][7:0] u; assign u = v; assign c = u[0] < a; endmodule
