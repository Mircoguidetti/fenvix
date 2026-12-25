module t_y5(input [7:0] d, output logic [7:0] y); logic [8:0] c; always_comb begin c = 0; for (int k = 0; k < 8; k++) c[k+1] = c[k] ^ d[k]; y = c[8:1]; end endmodule
