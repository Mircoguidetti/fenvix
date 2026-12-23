module k4(input clk, input [31:0] v, input signed [3:0] i, output reg q); always @(posedge clk) q <= v[i]; endmodule
