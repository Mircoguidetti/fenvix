module wide_shift_amount_sel(input clk, input signed [31:0] a, input [6:0] s, output logic [7:0] q, r);
  wire [69:0] n = 70'(s);
  wire signed [31:0] x = a >>> n;
  assign q = x[7:0]; assign r = x[31:24];
endmodule
