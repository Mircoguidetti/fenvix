interface cf; logic [31:0] w; wire [7:0] a = w[7:0], b = w[15:8]; modport s (input .g(a), input .z(b)); endinterface
module n22s (input clk, cf.s c, output logic [15:0] q); always_ff @(posedge clk) q <= 16'({c.z, c.g} + 1); endmodule
module n22 (input clk, input [31:0] d, output [15:0] q); cf c (); assign c.w = d; n22s u (.clk, .c(c.s), .q); endmodule
