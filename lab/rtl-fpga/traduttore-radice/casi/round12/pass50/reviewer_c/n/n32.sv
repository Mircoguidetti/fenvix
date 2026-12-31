interface cf; logic [15:0] w; modport s (input .dat(w), output .r(rr)); logic rr; endinterface
module n32s (input clk, cf.s c, output logic [15:0] q); logic [15:0] dat; logic r; assign r = q[0]; assign c.r = !r; always_ff @(posedge clk) begin dat <= c.dat; q <= dat; end endmodule
module n32 (input clk, input [15:0] d, output [15:0] q, output o); cf c (); assign c.w = d, o = c.rr; n32s u (.clk, .c(c), .q); endmodule
