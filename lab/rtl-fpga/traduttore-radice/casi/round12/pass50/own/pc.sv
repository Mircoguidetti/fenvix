module pc(input logic [15:0] s, output logic [7:0] y); logic [7:0] v; int k; always_comb begin k = 0; v = 0; for (int i = 0; i < 6; i++) begin v[3'(i)] = s[i]; k = i; end end assign y = v; endmodule
