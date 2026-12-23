module k15(input clk, input [7:0] x, input [4:0] i, output reg [35:4] q); always @(posedge clk) q[i] <= x[0]; endmodule
