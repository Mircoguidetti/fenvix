module k24(input clk, input [63:32] v, input [5:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
