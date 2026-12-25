module pow2_signed(input clk, input signed [6:0] s, output signed [69:0] q);
  wire signed [69:0] two = 70'sd2;
  assign q = two ** s;
endmodule
