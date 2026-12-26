module msl(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] m; always_latch if (!clk) m = d; always_latch if (clk) q = m; endmodule
