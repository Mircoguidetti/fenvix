module z06(input clk, input [95:0] c, input [1:0] i, output reg [31:0] r);
  always_ff @(posedge clk) r <= 8'(c[((1 - i) * 1 + 0) +: 39]);
endmodule
