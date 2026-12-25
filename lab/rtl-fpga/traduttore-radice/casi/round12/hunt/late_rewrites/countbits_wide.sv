module countbits_wide(input clk, input [69:0] a, input [63:0] b, output [31:0] q, r, s, t);
  assign q = $countbits(a, '1); assign r = $countbits(a, '0); assign s = $countbits({b, b}, '1, '0); assign t = $countbits(b, '0);
endmodule
