module c8(input logic [15:0] x, output logic [15:0] y); logic [12-1:0] f; always_comb begin f = '0; for (int i = 0; i < 4; i++) f[4 * i +: 4] = x[i +: 4]; end assign y = 16'(f); endmodule
