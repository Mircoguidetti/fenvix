`define M(x, y) ((x) + (y) * 2)
module macro_function(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= `M(d, c) ^ `M(a, `M(b, c));
endmodule

