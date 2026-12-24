package p; localparam logic [3:0] RV = 4'hA; endpackage
module j13_pkg_reset(input clk, input rst_n, input [3:0] a, output logic [7:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= p::RV; else q <= q + a; endmodule
