module k5(input clk, input [33:8] v, input [5:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
