module iw_cat_diff(input clk, input [7:0] a, b, c, input [40:0] k, output [80:0] q);
  assign q = {k, 32'(a < b) - 32'(b < c), a};
endmodule
