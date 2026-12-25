module huge_shift_right(input clk, input [31:0] a, output [31:0] q);
  wire [63:0] n = 64'h1_0000_0004;
  assign q = a >> n;
endmodule
