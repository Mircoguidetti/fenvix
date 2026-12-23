module latch_keyword(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  logic [7:0] t; always_latch if (a) t = d; always @(posedge clk) q <= t;
endmodule

