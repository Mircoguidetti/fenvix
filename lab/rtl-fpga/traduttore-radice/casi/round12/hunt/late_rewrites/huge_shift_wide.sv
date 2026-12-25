module huge_shift_wide(input clk, input [99:0] a, output [99:0] q, r, output signed [99:0] t);
  wire [79:0] n = 80'h1_0000_0000_0000_0005;
  assign q = a >> n;
  assign r = a << n;
  assign t = $signed(a) >>> n;
endmodule
