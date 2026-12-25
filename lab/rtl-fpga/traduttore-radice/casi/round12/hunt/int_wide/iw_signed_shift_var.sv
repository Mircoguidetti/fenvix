module iw_signed_shift_var(input clk, input signed [31:0] a, input [4:0] s, input [40:0] k, output [80:0] q);
  assign q = {k, a >>> s, 8'h5};
endmodule
