module h9(input clk, r, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff d[0], posedge r iff clk) if (r) q <= 0; else q <= d; endmodule
