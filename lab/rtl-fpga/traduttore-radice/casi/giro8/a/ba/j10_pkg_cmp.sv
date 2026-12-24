package p; localparam logic [2:0] ADD = 3'd6, SUB = 3'd5; endpackage
module j10_pkg_cmp import p::*; (input clk, input [2:0] op, input [7:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= (op == p::ADD) ? a + ADD : a - SUB; endmodule
