module pow2_wide_direct(input clk, input [6:0] s, output [99:0] q);
  assign q = 100'd2 ** s;
endmodule
