module g_neg_cb(input clk, input [3:0] a, output logic [7:0] z); logic [2:-1] s;
 always_comb begin s = '0; for (int i = 0; i < 4; i++) if (i < 2) s[i + 0] = a[i]; else s[i + 0] = ~a[i]; end
 assign z = s; endmodule
