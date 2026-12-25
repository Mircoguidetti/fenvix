module l_pair(input clk, input [3:0] d, output logic [3:0] m, s); always_latch if (!clk) m = d + s; always_latch if (clk) s = m; endmodule
