module t_d(input clk, input [3:0] a, input [3:0] m [4], output logic o); always_comb begin logic [3:0] k [4]; k = m; k[1] = a + 1; o = a inside {k}; end endmodule
