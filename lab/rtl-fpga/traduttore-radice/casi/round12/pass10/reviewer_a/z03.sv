module z03(input clk, input [95:0] c, input [1:0] i, input [7:0] d, output reg [95:0] r);
  always @(posedge clk) r[(1 - i) +: 8] <= d;
endmodule
