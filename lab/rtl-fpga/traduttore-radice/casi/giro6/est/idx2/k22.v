module k22(input clk, input [32:1] v, input [4:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
