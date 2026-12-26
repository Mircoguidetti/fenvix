//C clk=2
module m9(input clk, input [3:0] i, input [15:0] d, output logic [15:0] y, z);
 logic [3:0][3:0] m; assign m = d; assign y = m[i]; assign z = m[i[1:0] +: 2];
endmodule
