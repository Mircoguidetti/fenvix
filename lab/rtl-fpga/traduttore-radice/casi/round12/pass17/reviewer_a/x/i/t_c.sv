module t_c(input clk, input [3:0] a, input [3:0] m [4], output logic o); always_ff @(posedge clk) begin o <= 0; for (int i = 0; i < 4; i++) if (a + 4'(i) inside {m}) o <= 1; end endmodule
