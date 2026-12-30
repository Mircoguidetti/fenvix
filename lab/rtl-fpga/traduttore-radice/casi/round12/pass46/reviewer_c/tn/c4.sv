module c4(input logic [15:0] x, output logic [15:0] y); logic [8-1:0] f; always_comb begin f = '0; for (int i = 7; i >= 0; i--) f[i - 1] = x[i]; end assign y = 16'(f); endmodule
