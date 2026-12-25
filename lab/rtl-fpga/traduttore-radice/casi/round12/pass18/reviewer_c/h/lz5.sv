module t(input clk, input [7:0] a, output logic [31:0] o); always_comb begin o = 0; for (int i = 0; i < 4; i++) o += 100 / i + a; end endmodule
