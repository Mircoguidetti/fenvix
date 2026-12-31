interface cf; logic [31:0] w; logic we; wire [7:0] a = w[7:0], b = w[15:8]; wire [15:0] h = w[31:16]; modport s (input .g(a), input .z(b), input .hi(h), input we); endinterface
module n20s (input clk, cf.s c, output logic [15:0] q, k); always_ff @(posedge clk) if (c.we) begin q <= {c.z, c.g}; k <= c.hi; end endmodule
module n20 (input clk, we, input [31:0] d, output [15:0] q, k); cf c (); assign c.w = d, c.we = we; n20s u (.clk, .c(c.s), .q, .k); endmodule
