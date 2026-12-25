module huge_shift_signed(input clk, input signed [31:0] a, output signed [31:0] q);
  wire [63:0] n = 64'h1_0000_0004;
  assign q = a >>> n;
endmodule
