module l_simple(input clk, input en, input [3:0] d, output logic [3:0] q); always_latch if (en) q = d; endmodule
