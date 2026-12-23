module k9(input clk, input [7:0] x, input [1:0] i, output reg [15:0] q); always @(posedge clk) q[i -: 4] <= x[3:0]; endmodule
