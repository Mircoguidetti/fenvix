module iw_sext(input clk, input signed [7:0] a, input [40:0] k, output [80:0] q);
  assign q = {k, 32'(a), 8'h5};
endmodule
