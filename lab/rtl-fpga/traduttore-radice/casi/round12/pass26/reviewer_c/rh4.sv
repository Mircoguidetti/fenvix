module rh4(input clk, input [31:0] v0, output logic o1); wire v1 = 0; assign o1 = (32'h3 % 32'h0) > (v0 & (v1 ? 32'h5 : v0)); endmodule
