module g_pk_cb(input clk, input [3:0] a, output logic [7:0] z); logic [3:0][1:0] s;
 always_comb begin s = '0; for (int i = 0; i < 4; i++) if (i < 2) s[i + 1] = a[i]; else s[i + 1] = ~a[i]; end
 assign z = s; endmodule
