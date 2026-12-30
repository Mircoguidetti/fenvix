module a5(input clk, input [3:0][1:0] s, input [3:0][7:0] a, input [3:0] v, output logic [3:0][7:0] y);
always_comb begin y = '0; for (int i = 0; i < 4; i++) if (v[i]) y[(s[i] + i) % 4] |= a[i]; end endmodule
