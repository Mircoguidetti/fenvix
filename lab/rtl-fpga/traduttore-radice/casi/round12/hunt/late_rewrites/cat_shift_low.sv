module cat_shift_low(input clk, input signed [7:0] a, input [2:0] s, input [63:0] b, output [71:0] q);
  assign q = {b, a >>> s};
endmodule
