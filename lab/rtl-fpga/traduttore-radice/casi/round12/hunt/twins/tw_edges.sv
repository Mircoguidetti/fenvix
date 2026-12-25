module tw_edges(input clk, input [7:0] d, output logic [7:0] p, q); always_ff @(posedge clk) p <= d; always_ff @(negedge clk) q <= d; endmodule
