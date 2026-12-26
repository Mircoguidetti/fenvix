module top(input clk, input [15:0] a, input [3:0] i, output reg [15:0] y);
  logic [15:0] k; always_ff @(posedge clk) k <= a;
  always @(i) y = k + i;
endmodule
