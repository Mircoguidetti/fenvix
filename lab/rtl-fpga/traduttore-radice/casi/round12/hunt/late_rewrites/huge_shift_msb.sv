module huge_shift_msb(input clk, input [31:0] a, output [31:0] q);
  wire [39:0] n = 40'h1_0000_001f;
  assign q = {32{1'(a >> n)}};
endmodule
