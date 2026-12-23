module k7(input clk, input [0:25] v, input [5:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
