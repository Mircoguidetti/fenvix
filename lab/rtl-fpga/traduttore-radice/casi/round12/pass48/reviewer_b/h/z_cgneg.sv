module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic eq; always_ff @(negedge clk) eq <= en; wire g; and (g, clk, eq); always_ff @(posedge g) q <= d; always_ff @(posedge g or negedge rst_n) if (!rst_n) r <= 0; else r <= r + e;
endmodule
