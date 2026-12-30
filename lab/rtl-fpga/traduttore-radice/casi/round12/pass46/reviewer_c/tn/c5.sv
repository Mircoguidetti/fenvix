module c5(input logic [15:0] x, output logic [15:0] y); logic [6-1:0] f; always_comb begin f = '0; for (int i = 0; i < 4; i++) f[2 * i] = x[i]; end assign y = 16'(f); endmodule
