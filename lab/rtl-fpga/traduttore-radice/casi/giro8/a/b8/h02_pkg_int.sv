package p; parameter int K = -4; localparam logic signed [3:0] S = -2; endpackage
module h02_pkg_int(input clk, input signed [7:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= a > p::S ? a : p::K; endmodule
