//C clk=2
module m7(input clk, input signed [7:0] s, input [3:0] u, output logic [39:0] y, z, w, v);
 assign y = s ** u; assign z = 40'(s ** u); assign w = $signed(4'(s)) ** $signed(u); assign v = (-1) ** s;
endmodule
