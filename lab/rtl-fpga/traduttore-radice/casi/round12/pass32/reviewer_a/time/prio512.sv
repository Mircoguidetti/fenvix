module t(input clk, input [511:0] r, output logic [511:0] g); logic f; always_comb begin g = 0; f = 0; for (int i = 0; i < 512; i++) if (r[i] && !f) begin g[i] = 1; f = 1; end end endmodule
