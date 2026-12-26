module rh2(input clk, input [69:0] v0, output logic [69:0] o1); wire v1 = 0; assign o1 = (70'h3 % 70'h0) + (v1 ? 70'h5 : v0); endmodule
