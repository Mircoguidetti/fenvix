module z01(input clk, input [95:0] c, input [1:0] i, output [38:0] q, output [7:0] r, output [7:0] s);
  assign q = c[(1 - i) +: 39];
  assign r = c[(1 - i) +: 8];
  assign s = c[((2 - i) * 1 + 4) -: 8];
endmodule
