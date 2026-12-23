module k6(input clk, input [39:8] v, input [3:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
