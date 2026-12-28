module t(input clk, input s, input [511:0] r, q, output logic [511:0] g); always_comb begin for (int i = 0; i < 512; i++) if (s) g[i] = r[i]; else g[i] = i ? q[i] ^ g[i-1] : q[0]; end endmodule
