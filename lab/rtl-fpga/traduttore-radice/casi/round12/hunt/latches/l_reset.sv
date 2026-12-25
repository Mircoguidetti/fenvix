module l_reset(input clk, rst_n, input en, input [3:0] d, output logic [3:0] q); always_latch if (!rst_n) q = 0; else if (en) q = d; endmodule
