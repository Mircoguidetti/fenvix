package p; parameter logic signed [4:0] K = -4; endpackage
module e14_pkg_param(input clk, input signed [4:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= a + p::K;
endmodule
