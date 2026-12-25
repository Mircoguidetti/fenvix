module int_sum(input clk, input [3:0] a, b, output [31:0] q, r, s);
  assign q = (32'(a == b) - 32'(a > b)) >> 3;
  assign r = (32'(a == b) - 32'(a > b)) / 32'(a[0] ^ b[0]);
  assign s = 32'(a == b) * (32'd0 - 32'(a[0] == b[1])) >> 3;
endmodule
