module tw_init(input clk, input en, input [7:0] d, output logic [7:0] p = 1, q = 2); always_ff @(posedge clk) if (en) p <= d; always_ff @(posedge clk) if (en) q <= d; endmodule
