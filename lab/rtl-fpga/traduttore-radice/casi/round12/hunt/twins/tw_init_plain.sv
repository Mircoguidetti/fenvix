module tw_init_plain(input clk, input [7:0] d, output logic [7:0] p = 1, q = 2); always_ff @(posedge clk) p <= d; always_ff @(posedge clk) q <= d; endmodule
