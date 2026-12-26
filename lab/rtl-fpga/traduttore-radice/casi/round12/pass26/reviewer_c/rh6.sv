module rh6(input clk, input [69:0] v0, output logic o1); wire v1 = 0; assign o1 = (70'h3 % 70'h0) > (v0 & (v1 ? 70'h5 : v0)); endmodule
