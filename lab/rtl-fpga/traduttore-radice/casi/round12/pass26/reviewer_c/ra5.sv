module ra5(input clk, input [32:0] v, output logic [69:0] o1); wire [6:0] c = 7'h7f; assign o1 = 70'd3 % (70'h1 << c); endmodule
