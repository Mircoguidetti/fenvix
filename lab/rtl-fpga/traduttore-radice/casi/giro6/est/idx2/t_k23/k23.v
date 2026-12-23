module k23(input clk, input [31:0] v, input [4:0] i, output reg [7:0] q); always @(posedge clk) q <= v[i +: 8]; endmodule
