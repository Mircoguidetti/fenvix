module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4]; always_comb begin for (int k = 0; k < 4; k++) s[k] = 0; s[i] = a; s[i] = s[i] + 1; y = s[0]; end endmodule
