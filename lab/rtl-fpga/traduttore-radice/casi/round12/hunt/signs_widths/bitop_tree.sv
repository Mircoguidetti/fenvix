module bitop_tree(input clk, input [31:0] a, input [31:0] b, input [63:0] c, output [11:0] o);
  assign o[0] = a[0] & a[1] & ~a[2] & a[31];
  assign o[1] = a[0] ^ a[5] ^ ~a[7] ^ b[3] ^ 1'b1;
  assign o[2] = a[0] | ~a[1] | b[0] | ~b[31];
  assign o[3] = (a[3] & a[3]) ^ (a[4] ^ a[4]) ^ a[5];
  assign o[4] = (a & 32'h80000001) == 32'h80000001 && !a[4];
  assign o[5] = ^(a & 32'h0ff0) ^ ^b[15:4];
  assign o[6] = ~(&a[3:0]) | (|a[7:4] & ~a[0]);
  assign o[7] = c[0] & c[33] & ~c[63] & a[0];
  assign o[8] = ^{c[63], c[31], c[32], c[0]};
  assign o[9] = a[4] & ~a[4] | b[9];
  assign o[10] = (a[7:0] == 8'h5a) & a[8] & ~a[9];
  assign o[11] = !(a[1] == 1'b0) ^ (a[2] != 1'b1) ^ c[40];
endmodule
