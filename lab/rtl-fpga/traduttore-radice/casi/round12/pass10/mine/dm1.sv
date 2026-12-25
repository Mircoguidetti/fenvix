module dm1(input clk, input [99:0] a, b, c, input [6:0] s, output logic [99:0] y, z, w, output logic g);
 assign y = (a + b) % c; assign z = (a - b) / c; assign w = (a + b) >> s; assign g = (a - b) > c;
endmodule
