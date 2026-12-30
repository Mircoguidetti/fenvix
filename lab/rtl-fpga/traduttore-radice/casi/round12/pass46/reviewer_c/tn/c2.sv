module c2(input logic [15:0] x, output logic [15:0] y); logic [8-1:0] f; always_comb begin f = '0; for (int i = 0; i <= 8; i++) f[i] = x[i % 8]; end assign y = 16'(f); endmodule
