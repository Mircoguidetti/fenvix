module i09_impl(input clk, input a, input b, input [3:0] c, output reg [3:0] q); always @(posedge clk) q <= {(a -> b), (a <-> c), (c -> a), 1'b0}; endmodule
