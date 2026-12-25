module red_xor_signed(input clk, input signed a, output logic q, r, t);
  wire signed [31:0] w = a;
  wire signed [4:0] v = a;
  assign q = ^w; assign r = ^v; assign t = &w;
endmodule
