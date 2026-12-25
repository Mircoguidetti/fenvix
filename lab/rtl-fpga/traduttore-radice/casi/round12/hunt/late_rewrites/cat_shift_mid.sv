module cat_shift_mid(input clk, input signed [6:0] a, input signed [4:0] c, input [2:0] s, input [63:0] b, output logic [80:0] q);
  always_ff @(posedge clk) q <= {b[31:0], c >>> s, a >>> s, c >>> 1, b[63:32]};
endmodule
