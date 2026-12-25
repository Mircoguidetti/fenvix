module cat_neg_reduced(input clk, input [4:0] a, c, input [63:0] b, output q);
  assign q = ^{b, -a, ~c};
endmodule
