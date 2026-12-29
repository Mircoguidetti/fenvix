module t(input logic clk, input logic [7:0] d, output logic [7:0] q, r); always_ff @(posedge clk) q <= d; always_ff @(negedge clk) r <= q + 1; endmodule
