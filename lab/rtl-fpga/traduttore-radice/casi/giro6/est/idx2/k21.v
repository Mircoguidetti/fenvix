module k21(input clk, input [39:8] v, input [7:0] i, output reg q); always @(posedge clk) q <= v[i + 8]; endmodule
