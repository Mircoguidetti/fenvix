package p; localparam int W = 3; localparam logic [7:0] T = 8'hB1; endpackage
module h04_pkg_idx(input clk, input [2:0] a, input [15:0] v, output reg [7:0] q); always_ff @(posedge clk) q <= {p::T[a], v[a + p::W], v[p::W +: 3]}; endmodule
