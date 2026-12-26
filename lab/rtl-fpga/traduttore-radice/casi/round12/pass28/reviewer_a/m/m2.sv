//C clk=2
module m2(input clk, input [7:0] a, output logic [7:0] y, z, w);
 logic [7:0] k = 5; assign y = (a / (k ^ 5)) + 8'hx1; assign z = 8'bxxxx_0011 / a; assign w = 8'd200 % (a & 0);
endmodule
