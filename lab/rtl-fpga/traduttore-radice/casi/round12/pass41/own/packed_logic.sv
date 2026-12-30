module t(input clk, rst, en, input [4095:0] d, e, output logic [4095:0] q); always_comb begin q = '0; for (int i = 0; i < 4096; i++) begin q[i] = d[i]; if (e[i]) q[i] = ~d[i]; end end endmodule
