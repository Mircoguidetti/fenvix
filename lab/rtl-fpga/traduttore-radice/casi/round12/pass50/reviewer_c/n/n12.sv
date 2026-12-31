interface cf; logic [15:0] w; logic we; wire [7:0] a = w[7:0], b = w[15:8]; modport s (input .g(a), input .z(b), input we); endinterface
module n12s (input clk, cf.s c, output logic [15:0] q); always_ff @(posedge clk) if (c.we) q <= {c.z, c.g}; endmodule
module n12 (input clk, we, input [15:0] d, output [15:0] q); cf c (); assign c.w = d, c.we = we; n12s u (.clk, .c(c.s), .q); endmodule
