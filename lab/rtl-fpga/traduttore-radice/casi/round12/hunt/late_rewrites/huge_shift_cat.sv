module huge_shift_cat(input clk, input [15:0] a, b, output [31:0] q, r);
  wire [39:0] n = 40'h1_0000_0003;
  assign q = {a, b} >> n;
  assign r = {b, a} << n;
endmodule
