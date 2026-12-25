module tw_init_feedback(input clk, input [7:0] d, output logic [7:0] p = 1, q = 2); always_ff @(posedge clk) p <= p + d; always_ff @(posedge clk) q <= q + d; endmodule
