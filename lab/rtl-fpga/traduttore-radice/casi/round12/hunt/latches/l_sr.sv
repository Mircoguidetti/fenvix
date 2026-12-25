module l_sr(input clk, input s, r, output logic q); always_latch if (s) q = 1; else if (r) q = 0; endmodule
