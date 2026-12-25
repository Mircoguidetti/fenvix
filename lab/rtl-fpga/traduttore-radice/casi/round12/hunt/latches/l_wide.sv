module l_wide(input clk, input e, input [6:0] i, input [79:0] d, output logic [79:0] q); always_latch if (e) q[i % 72 +: 8] = d[7:0]; endmodule
