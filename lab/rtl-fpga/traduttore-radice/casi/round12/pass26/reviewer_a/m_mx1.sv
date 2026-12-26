module mx1(input clk, tck, sel, input [3:0] d, output logic [3:0] q); wire g = sel ? tck : clk; always_ff @(posedge g) q <= d + q; endmodule
