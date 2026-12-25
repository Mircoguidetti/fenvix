module not_compare_uses(input clk, input [7:0] a, b, input [31:0] c, output [5:0] q);
  wire [31:0] n = ~32'(a == b);
  wire [31:0] m = -32'(a < b);
  assign q = {n < c, m > c, n >= 32'h8000_0000, m == 32'hffff_ffff, n[31], ^m[31:5]};
endmodule
