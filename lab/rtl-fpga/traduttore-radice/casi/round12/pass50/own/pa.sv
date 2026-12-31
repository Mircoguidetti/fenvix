module pa(input logic [15:0] s, output logic [7:0] y); logic [7:0] v; int k; always_comb begin k = 0; v = 0; for (int i = 0; i < 8; i++) v[3'(i)] = s[i]; end assign y = v; endmodule
