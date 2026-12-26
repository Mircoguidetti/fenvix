module top(input [3:0] i, output [15:0] y, e);
  int k;
  always_comb begin k = 0; do k += 3; while (k < 32'(i)); y = 16'(k); end
  assign e = i <= 3 ? 3 : i <= 6 ? 6 : i <= 9 ? 9 : i <= 12 ? 12 : 15;
endmodule
