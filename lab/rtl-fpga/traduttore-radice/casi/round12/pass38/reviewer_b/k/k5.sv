module k5(input clk, input en, input [15:0] d, output logic [15:0] q, output logic [15:0] p);
logic [15:0] m; always_latch if (!clk) m <= en ? d : d >> 1; always_latch if (clk) q <= m + 1; always_ff @(negedge clk) p <= q ^ m;
endmodule
