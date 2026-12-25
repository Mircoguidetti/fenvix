module iw_cat_reg(input clk, input [7:0] a, b, c, input [40:0] k, output logic [80:0] q);
  always_ff @(posedge clk) q <= {k, 32'(a < b) - 32'(b < c), a};
endmodule
