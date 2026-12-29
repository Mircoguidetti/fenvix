module t(input g, input [3:0] d, input [1:0] a, output logic [3:0] q [4], output logic [3:0] y); always_latch if (g) q[a] = d; always_comb y = q[a] + 1; endmodule
