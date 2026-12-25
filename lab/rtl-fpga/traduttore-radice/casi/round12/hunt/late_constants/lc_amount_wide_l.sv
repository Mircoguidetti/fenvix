module lc_amount_wide_l(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'h1_0000_0000_0000_0000_0008 ^ {36'b0, zero};
  assign q = a[40:0] << m;
endmodule
