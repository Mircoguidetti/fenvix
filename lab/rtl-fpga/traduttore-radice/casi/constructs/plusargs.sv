module plusargs(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg p; initial p = $test$plusargs("x"); always @(posedge clk) q <= p + d;
endmodule

