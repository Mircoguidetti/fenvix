module sn_iff_alias_edges(input clk, input e, f, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge c2 iff e or negedge clk iff f) q <= q + d; endmodule
