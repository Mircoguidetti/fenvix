module t(input clk, clr, input [15:0] v, input [15:0][3:0] r, c, input [15:0][7:0] w, input [3:0] a, e, output logic [15:0] q);
 logic [15:0] n [16][16], m [16][16];
 always_comb begin for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) n[i][j] = clr ? 0 : m[i][j]; for (int l = 0; l < 16; l++) if (v[l]) n[r[l]][c[l]] = n[r[l]][c[l]] + w[l]; end
 always_ff @(posedge clk) begin m <= n; q <= m[a][e]; end
endmodule
