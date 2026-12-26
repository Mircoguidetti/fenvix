module ra2(input clk, input [32:0] v, output logic [69:0] o1); wire signed [6:0] c = 7'h7f; assign o1 = v % (70'h0 << c); endmodule
