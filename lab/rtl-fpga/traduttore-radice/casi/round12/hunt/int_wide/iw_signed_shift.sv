module iw_signed_shift(input clk, input signed [31:0] a, input [40:0] k, output [80:0] q);
  assign q = {k, a >>> 3, 8'h5};
endmodule
