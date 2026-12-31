interface cf; logic [31:0] w; wire [7:0] a = w[7:0], b = w[15:8]; modport s (input .g(a), input .z(b)); endinterface
module n21s (input clk, cf.s c, output logic [15:0] q); logic [$left(c.z):0] k; always_ff @(posedge clk) q <= {c.z, c.g}; endmodule
module n21 (input clk, input [31:0] d, output [15:0] q); cf c (); assign c.w = d; n21s u (.clk, .c(c.s), .q); endmodule
