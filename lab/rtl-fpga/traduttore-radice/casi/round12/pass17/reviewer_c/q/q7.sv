module t(input [7:0] a, input [1:0] i, output logic [7:0] y); logic [7:0] s [4]; always_comb begin s[0][3:0] = a[3:0]; s[0][7:4] = a[7:4]; s[1] = s[0] + 1; s[2] = 0; s[3] = 0; y = s[1]; end endmodule
