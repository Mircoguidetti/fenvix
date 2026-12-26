module fg(input clk, input [1:0][3:0][31:0] q, input [7:0][3:0] p, output logic [31:0] x, z, w, v, u, output logic [7:0][3:0] r, s);
int i, j; 
always_comb begin x = '0; for (i = 0; i < 2; i++) x ^= q[i][3]; end
always_comb begin z = '0; for (int a = 0; a < 2; a++) z ^= q[a][1][7:0]; end
always_comb begin int k; w = '0; k = 0; while (k < 8) begin w[k*4 +: 4] = p[k]; k++; end end
always_comb begin v = '0; repeat (1) for (j = 7; j >= 0; j--) v[j*4 +: 4] = p[7 - j]; end
always_comb foreach (p[m]) r[m] = p[7 - m];
always_ff @(posedge clk) foreach (s[m]) s[m] <= s[m] + p[m];
function automatic logic [3:0] f(input logic [7:0][3:0] t); f = 0; foreach (t[m]) f ^= t[m]; endfunction
assign u = f(p);
endmodule
