module huge_shift_direct(input clk, input [31:0] a, output [31:0] q, r, output signed [31:0] t);
  assign q = a >> 64'h1_0000_0004;
  assign r = a << 64'h1_0000_0004;
  assign t = $signed(a) >>> 64'h1_0000_0004;
endmodule
