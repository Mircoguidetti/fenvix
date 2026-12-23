module k14(input clk, input [0:31] v, input [4:0] i, output reg [3:0] q); always @(posedge clk) q <= v[i -: 4]; endmodule
