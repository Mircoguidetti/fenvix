module c7(input logic [15:0] x, output logic [15:0] y); logic [8-1:0] f; always_comb begin f = '0; for (int i = 0; i < 4; i++) f[2 * i + 1 +: 2] = x[i +: 2]; end assign y = 16'(f); endmodule
