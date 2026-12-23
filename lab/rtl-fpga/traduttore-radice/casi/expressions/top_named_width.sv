module top_named_width(input clk, input [1:0] s, input signed [3:0] a, output reg [7:0] q);
  always @(posedge clk) q <= a + $signed({1'b0, s});
endmodule
