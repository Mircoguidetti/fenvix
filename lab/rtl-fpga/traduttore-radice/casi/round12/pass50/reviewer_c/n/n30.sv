interface cf; logic [15:0] w; wire [7:0] a = w[7:0], b = w[15:8]; modport s (input .g(a), input .z(b)); endinterface
module n30s (input clk, cf.s c, output logic [7:0] q, r); logic [7:0] g; always_ff @(posedge clk) begin g <= g + 8'd1; q <= c.g; r <= c.z; end endmodule
module n30 (input clk, input [15:0] d, output [7:0] q, r); cf c (); assign c.w = d; n30s u (.clk, .c(c.s), .q, .r); endmodule
