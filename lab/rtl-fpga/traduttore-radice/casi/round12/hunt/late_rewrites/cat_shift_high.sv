module cat_shift_high(input clk, input signed [7:0] a, input [2:0] s, input [63:0] b, output [71:0] q);
  assign q = {a >>> s, b};
endmodule
