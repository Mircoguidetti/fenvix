module t(input clk, input [15:0] x, output logic [3:0] n, output logic v); always_comb begin n = 0; v = 0; for (int i = 15; i >= 0; i--) if (x[i]) begin n = 4'(i); v = 1; break; end end endmodule
