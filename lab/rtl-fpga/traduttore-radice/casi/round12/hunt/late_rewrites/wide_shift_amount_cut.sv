module wide_shift_amount_cut(input clk, input signed [39:0] a, input [5:0] s, output logic [7:0] q, output logic [31:0] r);
  wire [69:0] n = 70'(s);
  assign q = 8'(a >>> n); assign r = 32'(a >>> n);
endmodule
