module r14_large_const_mult(input clk, input [31:0] a, output reg [63:0] q); always @(posedge clk) q <= a * 64'hDEADBEEFCAFEF00D + 32'hFFFF_FFFF * a; endmodule
