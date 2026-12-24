package p; parameter [4:0] K = 5'd20; endpackage
module h01_pkg_unsigned(input clk, input [4:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= a + p::K; endmodule
