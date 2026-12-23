module k17(input clk, input [32:1] v, input [5:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
