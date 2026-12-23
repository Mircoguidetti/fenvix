module k10(input clk, input [7:0] x, input signed [2:0] i, output reg [15:0] q); always @(posedge clk) q[i] <= x[0]; endmodule
