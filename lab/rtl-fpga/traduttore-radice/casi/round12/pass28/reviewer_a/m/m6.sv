//C clk=2
module m6(input clk, input signed [7:0] s, e, input [7:0] u, output logic [15:0] y, z, w, v);
 assign y = (s ** e) >>> 1; assign z = 16'(s) ** e; assign w = u ** e; assign v = s ** u[1:0];
endmodule
