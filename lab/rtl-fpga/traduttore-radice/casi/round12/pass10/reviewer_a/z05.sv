module z05(input clk, input [31:0] i0, input [95:0] c, input [1:0] i, output reg [31:0] r);
  always_ff @(posedge clk) r <= 8'(i0 | c[(1 - i) +: 39]);
endmodule
