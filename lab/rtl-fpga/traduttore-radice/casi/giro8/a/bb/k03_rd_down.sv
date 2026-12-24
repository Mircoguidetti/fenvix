module k03_rd_down(input clk, input [3:0] i, input [11:0] d, output reg [3:0] q); always @(posedge clk) q <= d[i -: 4]; endmodule
