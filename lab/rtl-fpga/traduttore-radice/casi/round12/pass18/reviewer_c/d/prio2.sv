module t(input clk, input [7:0] r, output logic [2:0] g, output logic v); always_comb begin g = '0; v = 0; for (int i = 0; i < 8; i++) if (r[i]) begin g = i[2:0]; v = 1; break; end end endmodule
