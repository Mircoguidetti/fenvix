interface cf; logic [15:0] w; logic [7:0] x; modport s (input .g(w), input .z(x)); endinterface
module n14s (input clk, cf.s c, output logic [23:0] q, output logic [23:0] r); always_ff @(posedge clk) begin q <= {c.z, c.g}; r <= 24'(c.g + c.z); end endmodule
module n14 (input clk, input [15:0] d, input [7:0] e, output [23:0] q, r); cf c (); assign c.w = d, c.x = e; n14s u (.clk, .c(c.s), .q, .r); endmodule
