module l_chain(input clk, input e1, e2, input [3:0] d, output logic [3:0] a, b, c); always_latch if (e1) a = d; always_latch if (e2) b = a + 1; always_latch if (e1 & e2) c = b ^ a; endmodule
