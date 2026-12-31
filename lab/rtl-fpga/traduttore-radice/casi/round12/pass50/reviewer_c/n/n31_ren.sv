interface cf; logic [15:0] w; modport s (input .g(w)); endinterface
module n31s (input clk, cf.s c, output logic [15:0] q); logic [15:0] gx; always_ff @(posedge clk) begin gx <= gx + 1; q <= c.g; end endmodule
module n31 (input clk, input [15:0] d, output [15:0] q); cf c (); assign c.w = d; n31s u (.clk, .c(c), .q); endmodule
