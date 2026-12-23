module k20(input clk, input [39:8] v, input [2:0] i, output reg q); always @(posedge clk) q <= v[i - 3]; endmodule
