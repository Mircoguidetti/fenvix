module lc_cmp_ones(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [4:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = ~zero;
  assign q = {a <= m, a > m, a == m, $signed(a) > $signed(m), {8'b0, a[7:0]} < m[15:0]};
endmodule
