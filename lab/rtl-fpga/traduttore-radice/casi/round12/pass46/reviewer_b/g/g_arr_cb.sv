module g_arr_cb(input clk, input [3:0] a, output logic [7:0] z); logic s [0:3];
 always_comb begin foreach (s[q]) s[q] = 0; for (int i = 0; i < 4; i++) if (i < 2) s[i + 1] = a[i]; else s[i + 1] = ~a[i]; end
 assign z = {s[0], s[1], s[2], s[3]}; endmodule
