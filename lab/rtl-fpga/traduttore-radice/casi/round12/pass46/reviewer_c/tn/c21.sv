module c21(input logic [15:0] x, output logic [15:0] y); logic [8-1:0] f; always_comb begin f = '0; for (int i = 1; i <= 8; i = i * 2) f[i - 1] = x[i - 1]; end assign y = 16'(f); endmodule
