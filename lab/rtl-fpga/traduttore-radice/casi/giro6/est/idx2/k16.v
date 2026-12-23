module k16(input clk, input [39:8] v, input [5:0] i, output reg [3:0] q); always @(posedge clk) q <= v[i +: 4]; endmodule
