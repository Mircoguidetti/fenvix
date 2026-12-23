module k8(input clk, input [0:31] v, input [3:0] i, output reg [3:0] q); always @(posedge clk) q <= v[i +: 4]; endmodule
