module rh3(input clk, input [69:0] v0, output logic o1); wire [69:0] v1 = 0; assign o1 = (70'h3 % v1) > v0; endmodule
