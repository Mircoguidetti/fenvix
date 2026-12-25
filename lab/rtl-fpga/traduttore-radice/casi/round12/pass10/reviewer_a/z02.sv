module z02(input clk, input [95:0] c, input [1:0] i, output reg [7:0] r);
  always @(posedge clk) r <= 8'(c[(1 - i) +: 39]);
endmodule
