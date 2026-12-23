module k11(input clk, input [15:0] v, input [3:0] i, output reg q); always @(posedge clk) q <= v[i - 4'd3]; endmodule
