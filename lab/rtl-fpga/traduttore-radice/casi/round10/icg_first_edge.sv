// the usual clock gate cell, with its list of signals written by hand, and an enable made with a `!`: with its normal options Verilator misses the first clock edge
module ICG(input CK, input E, input TE, output GCK); reg l; always @(CK or E or TE) if (!CK) l <= E | TE; assign GCK = CK & l; endmodule
module icg_first_edge(input clk, input stop, input [7:0] d, output reg [7:0] q); wire g; ICG u(clk, !stop, 1'b0, g); always @(posedge g) q <= d; endmodule
