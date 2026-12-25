module iw_cat_wire(input clk, input [7:0] a, b, c, input [40:0] k, output [80:0] q);
  wire [31:0] diff = 32'(a < b) - 32'(b < c); assign q = {k, diff, a};
endmodule
