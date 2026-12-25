module lc_pow2_32(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [31:0] m = 32'd2 ^ zero[31:0];
  assign q = m ** s;
endmodule
