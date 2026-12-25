module t_c(input clk, input [7:0] a, output logic [7:0] o); always_latch if (!clk) for (int i = 0; i < 8; i++) o[i ^ 8] = a[i]; endmodule
