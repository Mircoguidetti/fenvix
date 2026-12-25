module iw_cat_not(input clk, input [7:0] a, b, input [40:0] k, output [80:0] q);
  assign q = {k, ~32'(a == b), 8'h5};
endmodule
