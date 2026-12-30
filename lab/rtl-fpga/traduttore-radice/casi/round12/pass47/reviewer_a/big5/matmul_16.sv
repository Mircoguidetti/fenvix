module t(input clk, input signed [15:0][15:0][7:0] a, b, output logic signed [15:0][15:0][19:0] c);
logic signed [19:0] s [16][16]; logic signed [7:0] x [16][16], y [16][16];
always_comb for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) begin x[i][j] = a[i][j]; y[i][j] = b[i][j]; end
always_comb for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) begin s[i][j] = 0; for (int k = 0; k < 16; k++) s[i][j] += x[i][k] * y[k][j]; end
always_ff @(posedge clk) for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) c[i][j] <= s[i][j];
endmodule
