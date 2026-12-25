module i_neg_first(input clk, input [3:0] d, output logic [3:0] q, r); initial q = 4'd3; always_ff @(negedge clk) q <= q + d; always_ff @(posedge clk) r <= q; endmodule
