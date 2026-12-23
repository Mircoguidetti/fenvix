module logical_equivalence(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  always @(posedge clk) q <= {(a <-> b), (a -> b), (d <-> e), (c -> 1'b0)};
endmodule

