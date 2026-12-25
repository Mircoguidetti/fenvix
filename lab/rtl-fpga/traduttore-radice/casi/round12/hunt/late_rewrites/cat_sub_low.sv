module cat_sub_low(input clk, input [4:0] a, c, input [90:0] b, output [97:0] q);
  assign q = {b, 1'b0, 5'(a - c), 1'b1};
endmodule
