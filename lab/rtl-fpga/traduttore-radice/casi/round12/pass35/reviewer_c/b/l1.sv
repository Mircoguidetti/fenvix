module t(input clk, input en, input [3:0] d, output logic [3:0] q); logic e; always_latch if (!clk) e = en; wire g = clk & e; always_ff @(posedge g) q <= q + d; endmodule
