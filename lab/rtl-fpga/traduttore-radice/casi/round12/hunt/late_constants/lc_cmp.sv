module lc_cmp(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [5:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = 64'h8000_0000_0000_0000 ^ zero;
  assign q = {a < m, a >= m, $signed(a) < $signed(m), a[31:0] > m[31:0], {8'b0, a[7:0]} < m[63:48], {8'b0, a[7:0]} == m[63:48]};
endmodule
