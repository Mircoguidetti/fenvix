module k2(input clk, input [31:0] v, input [2:0] i, output reg [3:0] q); always @(posedge clk) q <= v[i -: 4]; endmodule
